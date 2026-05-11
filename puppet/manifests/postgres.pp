# Illustrative Puppet sample only. Docker Compose is the local lab runtime.
class db_platform_lab::postgres (
  String $package_name = 'postgresql',
  String $service_name = 'postgresql',
  String $config_path  = '/etc/postgresql/postgresql.conf',
) {
  package { $package_name:
    ensure => present,
  }

  file { $config_path:
    ensure  => file,
    owner   => 'postgres',
    group   => 'postgres',
    mode    => '0644',
    content => template('db_platform_lab/postgresql.conf.erb'),
    require => Package[$package_name],
    notify  => Service[$service_name],
  }

  service { $service_name:
    ensure     => running,
    enable     => true,
    hasstatus  => true,
    hasrestart => true,
    require    => Package[$package_name],
  }
}
