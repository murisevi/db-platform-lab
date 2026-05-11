# Illustrative Puppet sample only. Docker Compose is the local lab runtime.
class db_platform_lab::mysql (
  String $package_name = 'mysql-server',
  String $service_name = 'mysql',
  String $config_path  = '/etc/mysql/mysql.conf.d/db-platform-lab.cnf',
) {
  package { $package_name:
    ensure => present,
  }

  file { $config_path:
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => template('db_platform_lab/my.cnf.erb'),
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
