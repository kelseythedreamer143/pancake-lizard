project('xdg-desktop-portal-pancake-lizard', 'c',
  version: '1.0.0',
  license: 'BSD-2-Clause',
  default_options: [
    'c_std=c11',
    'warning_level=2',
  ],
)

gio = dependency('glib-2.0', version: '>= 2.58')
gio_unix = dependency('gio-unix-2.0')

executable('xdg-desktop-portal-pancake-lizard',
  'src/main.c',
  dependencies: [gio, gio_unix],
  install: true,
)

# D-Bus session service file (D-Bus activation)
install_data(
  'data/org.freedesktop.impl.portal.desktop.pancake-lizard.service',
  install_dir: join_paths(get_option('datadir'), 'dbus-1', 'services'),
)

# Portal metadata for xdg-desktop-portal discovery
install_data(
  'data/pancake-lizard.portal',
  install_dir: join_paths(get_option('datadir'), 'xdg-desktop-portal', 'portals'),
)
