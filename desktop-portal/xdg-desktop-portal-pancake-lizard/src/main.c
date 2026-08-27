/*
 * xdg-desktop-portal-pancake-lizard
 *
 * Minimal xdg-desktop-portal backend for Pancake Lizard (X11/dwm).
 * Implements org.freedesktop.impl.portal.OpenURI only.
 *
 * Copyright (c) 2026 Aubrey
 * SPDX-License-Identifier: BSD-2-Clause
 */

#include <gio/gio.h>
#include <glib.h>
#include <glib-unix.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <unistd.h>
#include <fcntl.h>
#include <sys/stat.h>

/* ── constants ─────────────────────────────────────────────────────── */

#define BACKEND_BUS_NAME    "org.freedesktop.impl.portal.desktop.pancake_lizard"
#define DESKTOP_OBJECT_PATH "/org/freedesktop/portal/desktop"
#define OPEN_URI_IFACE      "org.freedesktop.impl.portal.OpenURI"
#define REQUEST_IFACE       "org.freedesktop.impl.portal.Request"

#define PORTAL_RESPONSE_SUCCESS   0
#define PORTAL_RESPONSE_CANCELLED 1
#define PORTAL_RESPONSE_OTHER     2

#define OPEN_URI_VERSION 5

/* ── global state ──────────────────────────────────────────────────── */

static GMainLoop       *main_loop;
static GDBusConnection *bus_connection;
static GHashTable      *requests;        /* handle_path → RequestData* */
static guint            exported_id;

/* ── request tracking ──────────────────────────────────────────────── */

typedef struct {
    char *handle_path;
    guint export_id;
} RequestData;

static RequestData *
request_data_new (const char *handle_path)
{
    RequestData *r = g_new0 (RequestData, 1);
    r->handle_path = g_strdup (handle_path);
    return r;
}

static void
request_data_free (RequestData *r)
{
    if (r) {
        g_free (r->handle_path);
        g_free (r);
    }
}

/* ── response helpers ──────────────────────────────────────────────── */

static void
emit_response (const char *handle_path,
               guint       response,
               GVariant   *results)
{
    GVariantBuilder builder;
    g_autoptr(GError) err = NULL;

    g_variant_builder_init (&builder, G_VARIANT_TYPE_VARDICT);
    if (results)
        g_variant_builder_add_value (&builder, results);

    g_dbus_connection_emit_signal (
        bus_connection, NULL, handle_path,
        REQUEST_IFACE, "Response",
        g_variant_new ("(u@a{sv})",
                       response,
                       g_variant_builder_end (&builder)),
        &err);

    if (err)
        g_warning ("emit Response on %s: %s", handle_path, err->message);
}

static void
emit_success (const char *handle_path)
{
    emit_response (handle_path, PORTAL_RESPONSE_SUCCESS, NULL);
}

static void
emit_error (const char *handle_path, const char *msg)
{
    GVariantBuilder b;
    g_variant_builder_init (&b, G_VARIANT_TYPE_VARDICT);
    g_variant_builder_add (&b, "{sv}", "error", g_variant_new_string (msg));
    emit_response (handle_path, PORTAL_RESPONSE_OTHER,
                   g_variant_builder_end (&b));
}

/* ── request lifecycle ─────────────────────────────────────────────── */

static const char request_xml[] =
    "<node>"
    "  <interface name='" REQUEST_IFACE "'>"
    "    <method name='Close'/>"
    "  </interface>"
    "</node>";

static void
unexport_request (const char *handle_path)
{
    RequestData *r = g_hash_table_lookup (requests, handle_path);
    if (r) {
        if (r->export_id > 0)
            g_dbus_connection_unregister_object (bus_connection, r->export_id);
        g_hash_table_remove (requests, handle_path);
    }
}

static gboolean
export_request (const char *handle_path, GDBusConnection *conn)
{
    g_autoptr(GError) error = NULL;
    g_autoptr(GDBusNodeInfo) node = NULL;
    GDBusInterfaceInfo *iface;

    node = g_dbus_node_info_new_for_xml (request_xml, &error);
    if (!node) {
        g_warning ("request XML: %s", error->message);
        return FALSE;
    }

    iface = g_dbus_node_info_lookup_interface (node, REQUEST_IFACE);
    if (!iface) {
        g_warning ("no " REQUEST_IFACE " in XML");
        return FALSE;
    }

    /* Request vtable — Close does nothing; we just keep the object alive */
    static const GDBusInterfaceVTable req_vtable = { NULL, NULL, NULL, {0} };

    guint id = g_dbus_connection_register_object (
        conn, handle_path, iface, &req_vtable, NULL, NULL, &error);

    if (id == 0) {
        g_warning ("export Request %s: %s", handle_path, error->message);
        return FALSE;
    }

    RequestData *r = request_data_new (handle_path);
    r->export_id = id;
    g_hash_table_insert (requests, r->handle_path, r);
    return TRUE;
}

static char *
make_handle_path (const char *token)
{
    if (token && token[0])
        return g_strdup_printf (DESKTOP_OBJECT_PATH "/request/%s", token);
    /* no token — generate a unique path */
    return g_strdup_printf (DESKTOP_OBJECT_PATH "/request/%p", (void*)token);
}

static const char *
opt_string (GVariant *opts, const char *key)
{
    const char *v = NULL;
    if (opts)
        g_variant_lookup (opts, key, "&s", &v);
    return v;
}

/* ── URI opening ───────────────────────────────────────────────────── */

static gboolean
launch_uri (const char *uri, GError **err)
{
    const char *scheme_raw = g_uri_peek_scheme (uri);
    g_autofree char *scheme = g_strdup (scheme_raw);

    /* file:// → try content-type guessing */
    if (g_strcmp0 (scheme, "file") == 0) {
        g_autoptr(GFile) file = g_file_new_for_uri (uri);
        g_autofree char *path = g_file_get_path (file);
        if (path) {
            g_autofree char *ctype = g_content_type_guess (path, NULL, 0, NULL);
            if (ctype) {
                g_autoptr(GAppInfo) app = g_app_info_get_default_for_type (ctype, TRUE);
                if (app) {
                    GList *uris = NULL;
                    uris = g_list_prepend (uris, (char *)uri);
                    gboolean ok = g_app_info_launch_uris (app, uris, NULL, err);
                    g_list_free (uris);
                    return ok;
                }
            }
        }
    }

    /* general: default handler for scheme */
    {
        g_autoptr(GAppInfo) app = g_app_info_get_default_for_uri_scheme (scheme);
        if (app) {
            GList *uris = NULL;
            uris = g_list_prepend (uris, (char *)uri);
            gboolean ok = g_app_info_launch_uris (app, uris, NULL, err);
            g_list_free (uris);
            return ok;
        }
    }

    /* fallback: let GIO find anything */
    return g_app_info_launch_default_for_uri (uri, NULL, err);
}

static gboolean
launch_path (const char *path, GError **err)
{
    g_autofree char *uri = g_filename_to_uri (path, NULL, err);
    if (!uri) return FALSE;
    return launch_uri (uri, err);
}

/* ── fd resolution ─────────────────────────────────────────────────── */

static char *
resolve_fd_path (GUnixFDList *fd_list, gint idx)
{
    if (!fd_list) return NULL;
    gint fd = g_unix_fd_list_get (fd_list, idx, NULL);
    if (fd < 0) return NULL;

    char buf[64];
    snprintf (buf, sizeof buf, "/proc/self/fd/%d", fd);

    g_autoptr(GFile) f = g_file_new_for_path (buf);
    if (!g_file_query_exists (f, NULL))
        return NULL;
    return g_file_read_link (buf, NULL);
}

/* ── SchemeSupported ───────────────────────────────────────────────── */

static const char *const always_supported[] = {
    "http", "https", "ftp", "ftps", "file",
    "mailto", "tel", "ssh", "sftp",
    "xmpp", "irc", "sms", "geo", "market", NULL
};

static gboolean
scheme_known (const char *scheme)
{
    for (const char *const *s = always_supported; *s; s++)
        if (g_ascii_strcasecmp (scheme, *s) == 0) return TRUE;
    return FALSE;
}

static gboolean
scheme_has_handler (const char *scheme)
{
    g_autoptr(GAppInfo) app = g_app_info_get_default_for_uri_scheme (scheme);
    return app != NULL;
}

/* ── method dispatch ───────────────────────────────────────────────── */

static void
on_method_call (GDBusConnection       *conn G_GNUC_UNUSED,
                const char            *sender G_GNUC_UNUSED,
                const char            *object_path G_GNUC_UNUSED,
                const char            *interface_name G_GNUC_UNUSED,
                const char            *method_name,
                GVariant              *parameters,
                GDBusMethodInvocation *invocation,
                gpointer               user_data G_GNUC_UNUSED)
{
    GUnixFDList *fd_list;

    /* ── OpenURI ── */
    if (g_strcmp0 (method_name, "OpenURI") == 0) {
        const char *app_id, *parent_win, *uri;
        g_autoptr(GVariant) opts = NULL;
        g_variant_get (parameters, "(&s&s&s@a{sv})",
                       &app_id, &parent_win, &uri, &opts);

        g_autofree char *tok = g_strdup (opt_string (opts, "handle_token"));
        g_autofree char *handle = make_handle_path (tok);

        g_debug ("OpenURI: app=%s uri=%s handle=%s", app_id, uri, handle);

        /* validate */
        {
            g_autoptr(GError) e = NULL;
            if (!g_uri_is_valid (uri, G_URI_FLAGS_NONE, &e)) {
                g_dbus_method_invocation_return_error (
                    invocation, g_dbus_error_quark (),
                    PORTAL_RESPONSE_OTHER,
                    "Invalid URI: %s", e->message);
                return;
            }
        }

        if (!export_request (handle, conn)) {
            g_dbus_method_invocation_return_dbus_error (
                invocation, "org.freedesktop.DBus.Error.Failed",
                "Could not create Request object");
            return;
        }

        /* return handle to frontend */
        g_dbus_method_invocation_return_value (
            invocation, g_variant_new ("(o)", handle));

        /* do the work */
        {
            g_autoptr(GError) e = NULL;
            if (!launch_uri (uri, &e)) {
                g_warning ("OpenURI: %s", e->message);
                emit_error (handle, e->message);
            } else {
                emit_success (handle);
            }
        }

        unexport_request (handle);
        return;
    }

    /* ── OpenFile ── */
    if (g_strcmp0 (method_name, "OpenFile") == 0) {
        const char *app_id, *parent_win;
        gint fd_idx;
        g_autoptr(GVariant) opts = NULL;
        g_variant_get (parameters, "(&s&sha{sv})",
                       &app_id, &parent_win, &fd_idx, &opts);

        fd_list = g_dbus_message_get_unix_fd_list (
            g_dbus_method_invocation_get_message (invocation));

        g_autofree char *tok = g_strdup (opt_string (opts, "handle_token"));
        g_autofree char *handle = make_handle_path (tok);

        g_autofree char *path = resolve_fd_path (fd_list, fd_idx);
        if (!path) {
            g_dbus_method_invocation_return_error (
                invocation, g_dbus_error_quark (),
                PORTAL_RESPONSE_OTHER,
                "Could not resolve file descriptor");
            return;
        }

        g_debug ("OpenFile: app=%s path=%s handle=%s", app_id, path, handle);

        if (!export_request (handle, conn)) {
            g_dbus_method_invocation_return_dbus_error (
                invocation, "org.freedesktop.DBus.Error.Failed",
                "Could not create Request object");
            return;
        }

        g_dbus_method_invocation_return_value (
            invocation, g_variant_new ("(o)", handle));

        {
            g_autoptr(GError) e = NULL;
            if (!launch_path (path, &e)) {
                g_warning ("OpenFile: %s", e->message);
                emit_error (handle, e->message);
            } else {
                emit_success (handle);
            }
        }

        unexport_request (handle);
        return;
    }

    /* ── OpenDirectory ── */
    if (g_strcmp0 (method_name, "OpenDirectory") == 0) {
        const char *app_id, *parent_win;
        gint fd_idx;
        g_autoptr(GVariant) opts = NULL;
        g_variant_get (parameters, "(&s&sha{sv})",
                       &app_id, &parent_win, &fd_idx, &opts);

        fd_list = g_dbus_message_get_unix_fd_list (
            g_dbus_method_invocation_get_message (invocation));

        g_autofree char *tok = g_strdup (opt_string (opts, "handle_token"));
        g_autofree char *handle = make_handle_path (tok);

        g_autofree char *path = resolve_fd_path (fd_list, fd_idx);
        if (!path) {
            g_dbus_method_invocation_return_error (
                invocation, g_dbus_error_quark (),
                PORTAL_RESPONSE_OTHER,
                "Could not resolve file descriptor");
            return;
        }

        g_debug ("OpenDirectory: app=%s path=%s handle=%s", app_id, path, handle);

        if (!export_request (handle, conn)) {
            g_dbus_method_invocation_return_dbus_error (
                invocation, "org.freedesktop.DBus.Error.Failed",
                "Could not create Request object");
            return;
        }

        g_dbus_method_invocation_return_value (
            invocation, g_variant_new ("(o)", handle));

        /* open parent directory (or directory itself) */
        {
            g_autoptr(GError) e = NULL;
            g_autoptr(GFile) file = g_file_new_for_path (path);
            g_autoptr(GFileInfo) info = NULL;
            char *dir_uri = NULL;

            info = g_file_query_info (file, G_FILE_ATTRIBUTE_STANDARD_TYPE,
                                      G_FILE_QUERY_INFO_NONE, NULL, &e);
            if (info &&
                g_file_info_get_file_type (info) == G_FILE_TYPE_DIRECTORY) {
                dir_uri = g_file_get_uri (file);
            } else {
                g_autoptr(GFile) parent = g_file_get_parent (file);
                if (parent)
                    dir_uri = g_file_get_uri (parent);
            }

            if (dir_uri) {
                if (!launch_uri (dir_uri, &e)) {
                    g_warning ("OpenDirectory: %s", e->message);
                    emit_error (handle, e->message);
                } else {
                    emit_success (handle);
                }
                g_free (dir_uri);
            } else {
                emit_error (handle, "Could not determine directory");
            }
        }

        unexport_request (handle);
        return;
    }

    /* ── SchemeSupported ── */
    if (g_strcmp0 (method_name, "SchemeSupported") == 0) {
        const char *app_id, *parent_win, *scheme;
        g_autoptr(GVariant) opts = NULL;
        g_variant_get (parameters, "(&s&s&s@a{sv})",
                       &app_id, &parent_win, &scheme, &opts);

        gboolean supported = (scheme && scheme[0])
            && (scheme_known (scheme) || scheme_has_handler (scheme));

        g_debug ("SchemeSupported: scheme=%s → %s",
                 scheme, supported ? "yes" : "no");

        g_dbus_method_invocation_return_value (
            invocation, g_variant_new ("(b)", supported));
        return;
    }

    /* unknown method */
    g_dbus_method_invocation_return_error (
        invocation, G_DBUS_ERROR, G_DBUS_ERROR_UNKNOWN_METHOD,
        "Unknown method %s", method_name);
}

/* ── introspection XML ─────────────────────────────────────────────── */

static const char introspection_xml[] =
    "<node>"
    "  <interface name='" OPEN_URI_IFACE "'>"
    "    <method name='OpenURI'>"
    "      <arg type='s' name='app_id' direction='in'/>"
    "      <arg type='s' name='parent_window' direction='in'/>"
    "      <arg type='s' name='uri' direction='in'/>"
    "      <arg type='a{sv}' name='options' direction='in'/>"
    "      <arg type='o' name='handle' direction='out'/>"
    "    </method>"
    "    <method name='OpenFile'>"
    "      <annotation name='org.gtk.GDBus.C.UnixFD' value='true'/>"
    "      <arg type='s' name='app_id' direction='in'/>"
    "      <arg type='s' name='parent_window' direction='in'/>"
    "      <arg type='h' name='fd' direction='in'/>"
    "      <arg type='a{sv}' name='options' direction='in'/>"
    "      <arg type='o' name='handle' direction='out'/>"
    "    </method>"
    "    <method name='OpenDirectory'>"
    "      <annotation name='org.gtk.GDBus.C.UnixFD' value='true'/>"
    "      <arg type='s' name='app_id' direction='in'/>"
    "      <arg type='s' name='parent_window' direction='in'/>"
    "      <arg type='h' name='fd' direction='in'/>"
    "      <arg type='a{sv}' name='options' direction='in'/>"
    "      <arg type='o' name='handle' direction='out'/>"
    "    </method>"
    "    <method name='SchemeSupported'>"
    "      <arg type='s' name='app_id' direction='in'/>"
    "      <arg type='s' name='parent_window' direction='in'/>"
    "      <arg type='s' name='scheme' direction='in'/>"
    "      <arg type='a{sv}' name='options' direction='in'/>"
    "      <arg type='b' name='supported' direction='out'/>"
    "    </method>"
    "    <property name='version' type='u' access='read'/>"
    "  </interface>"
    "</node>";

/* ── bus lifecycle ─────────────────────────────────────────────────── */

static void
on_name_acquired (GDBusConnection *conn G_GNUC_UNUSED,
                  const char      *name,
                  gpointer         data G_GNUC_UNUSED)
{
    g_debug ("Name acquired: %s", name);
}

static void
on_name_lost (GDBusConnection *conn G_GNUC_UNUSED,
              const char      *name,
              gpointer         data G_GNUC_UNUSED)
{
    g_warning ("Name lost: %s", name);
    g_main_loop_quit (main_loop);
}

/* ── main ──────────────────────────────────────────────────────────── */

static gboolean opt_replace  = FALSE;
static gboolean opt_verbose  = FALSE;
static gboolean opt_version  = FALSE;

static const GOptionEntry entries[] = {
    { "replace",  'r', 0, G_OPTION_ARG_NONE, &opt_replace,
      "Replace existing instance", NULL },
    { "verbose",  'v', 0, G_OPTION_ARG_NONE, &opt_verbose,
      "Enable debug output", NULL },
    { "version",  'V', 0, G_OPTION_ARG_NONE, &opt_version,
      "Show version", NULL },
    { NULL }
};

int
main (int argc, char *argv[])
{
    g_autoptr(GOptionContext) ctx = NULL;
    g_autoptr(GError) error = NULL;

    ctx = g_option_context_new ("— Pancake Lizard portal backend");
    g_option_context_add_main_entries (ctx, entries, NULL);

    if (!g_option_context_parse (ctx, &argc, &argv, &error)) {
        g_printerr ("option parsing: %s\n", error->message);
        return 1;
    }

    if (opt_version) {
        g_print ("xdg-desktop-portal-pancake-lizard 1.0.0\n");
        return 0;
    }

    if (opt_verbose)
        g_setenv ("G_MESSAGES_DEBUG", "all", TRUE);

    main_loop = g_main_loop_new (NULL, FALSE);
    requests  = g_hash_table_new_full (g_str_hash, g_str_equal,
                                       NULL, (GDestroyNotify)request_data_free);

    bus_connection = g_bus_get_sync (G_BUS_TYPE_SESSION, NULL, &error);
    if (!bus_connection) {
        g_printerr ("session bus: %s\n", error->message);
        return 1;
    }

    /* Export our interface on the well-known desktop object path */
    {
        g_autoptr(GDBusNodeInfo) node = NULL;
        GDBusInterfaceInfo *iface;

        node = g_dbus_node_info_new_for_xml (introspection_xml, &error);
        if (!node) {
            g_printerr ("introspection XML: %s\n", error->message);
            return 1;
        }

        iface = g_dbus_node_info_lookup_interface (node, OPEN_URI_IFACE);
        if (!iface) {
            g_printerr ("no " OPEN_URI_IFACE " interface in XML\n");
            return 1;
        }

        static const GDBusInterfaceVTable vtable = {
            .method_call = on_method_call,
        };

        exported_id = g_dbus_connection_register_object (
            bus_connection,
            DESKTOP_OBJECT_PATH,
            iface,
            &vtable,
            NULL, NULL, &error);

        if (exported_id == 0) {
            g_printerr ("register object: %s\n", error->message);
            return 1;
        }

        g_debug ("Exported " OPEN_URI_IFACE " at %s", DESKTOP_OBJECT_PATH);
    }

    GBusNameOwnerFlags flags = G_BUS_NAME_OWNER_FLAGS_ALLOW_REPLACEMENT;
    if (opt_replace)
        flags |= G_BUS_NAME_OWNER_FLAGS_REPLACE;

    guint owner_id = g_bus_own_name_on_connection (
        bus_connection,
        BACKEND_BUS_NAME,
        flags,
        on_name_acquired,
        on_name_lost,
        NULL, NULL);

    g_debug ("Starting %s …", BACKEND_BUS_NAME);
    g_main_loop_run (main_loop);

    g_bus_unown_name (owner_id);
    if (exported_id > 0)
        g_dbus_connection_unregister_object (bus_connection, exported_id);
    g_hash_table_unref (requests);
    g_object_unref (bus_connection);
    g_main_loop_unref (main_loop);

    return 0;
}
