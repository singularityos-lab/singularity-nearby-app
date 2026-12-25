project('singularity-nearby-app', 'c',
  version: '0.1.0',
  meson_version: '>= 0.59.0'
)

i18n = import('i18n')
add_project_arguments('-DGETTEXT_PACKAGE="singularity-nearby-app"', language: 'c')
subdir('po')

foundation_binary = get_option('foundation_binary')

if get_option('legacy_vala')
  add_languages('vala', native: false)

  gtk_dep = dependency('sit-1', version: '>= 4.16')
  gee_dep = dependency('gee-0.8')
  gio_dep = dependency('gio-2.0')
  gio_unix_dep = dependency('gio-unix-2.0')

  libsingularity_dep = dependency('singularity-1.0',
    fallback: ['libsingularity', 'libsingularity_dep']
  )

  if not meson.is_subproject() and libsingularity_dep.type_name() == 'internal'
    libsingularity_vapi_dir = join_paths(meson.project_build_root(), 'subprojects', 'libsingularity')
    add_project_arguments(['--vapidir=' + libsingularity_vapi_dir], language: 'vala')
  endif

  model_sources = files(
    'legacy/src/format.vala',
    'legacy/src/transfer_store.vala',
  )

  executable('singularity-nearby-app',
    model_sources + files(
      'legacy/src/drop_zone.vala',
      'legacy/src/pairing_view.vala',
      'legacy/src/device_view.vala',
      'legacy/src/screen_view.vala',
      'legacy/src/messages_view.vala',
      'legacy/src/notifications_view.vala',
      'legacy/src/received_view.vala',
      'legacy/src/send_dialogs.vala',
      'legacy/src/window.vala',
      'legacy/src/search.vala',
      'legacy/src/app.vala',
      'legacy/src/agent_intents.vala',
    ),
    dependencies: [gtk_dep, gee_dep, gio_dep, gio_unix_dep, libsingularity_dep],
    install: true
  )

  format_test = executable('nearby-app-format-test',
    model_sources + files('legacy/tests/format_test.vala'),
    dependencies: [gtk_dep, gee_dep, gio_dep, libsingularity_dep],
  )
  test('nearby-app-format', format_test, env: ['LC_ALL=C'])
elif foundation_binary == ''
  foundationc = find_program('foundationc')
  run_command('foundation', 'package', 'prepare', meson.current_source_dir() / 'singularity-nearby-app', check: true)
  custom_target('singularity-nearby-app',
    output: 'singularity-nearby-app',
    command: [foundationc, 'build', meson.current_source_dir() / 'singularity-nearby-app',
              '--backend', 'llvm', '-o', '@OUTPUT@'],
    build_always_stale: true,
    build_by_default: true,
    install: true,
    install_dir: get_option('bindir')
  )
else
  install_data(foundation_binary,
    rename: 'singularity-nearby-app',
    install_mode: 'rwxr-xr-x',
    install_dir: get_option('bindir')
  )
endif

install_data('data/dev.sinty.Nearby.desktop',
  install_dir: get_option('datadir') / 'applications'
)

install_data('data/dev.sinty.Nearby.search-provider.ini',
  rename: 'dev.sinty.Nearby.ini',
  install_dir: get_option('datadir') / 'singularity' / 'search-providers'
)

service_conf = configuration_data()
service_conf.set('bindir', get_option('prefix') / get_option('bindir'))
configure_file(
  input: 'data/dev.sinty.Nearby.App.service.in',
  output: 'dev.sinty.Nearby.App.service',
  configuration: service_conf,
  install_dir: get_option('datadir') / 'dbus-1' / 'services'
)

install_subdir('guide/C',
  install_dir: get_option('datadir') / 'singularity' / 'help'
)
