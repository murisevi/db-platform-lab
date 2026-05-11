# Illustrative Puppet sample only. Docker Compose runs exporters in this lab.
class db_platform_lab::exporters (
  String $postgres_exporter_service = 'postgres-exporter',
  String $mysql_exporter_service    = 'mysql-exporter',
) {
  package { 'prometheus-postgres-exporter':
    ensure => present,
  }

  package { 'prometheus-mysqld-exporter':
    ensure => present,
  }

  service { $postgres_exporter_service:
    ensure    => running,
    enable    => true,
    hasstatus => true,
    require   => Package['prometheus-postgres-exporter'],
  }

  service { $mysql_exporter_service:
    ensure    => running,
    enable    => true,
    hasstatus => true,
    require   => Package['prometheus-mysqld-exporter'],
  }
}
