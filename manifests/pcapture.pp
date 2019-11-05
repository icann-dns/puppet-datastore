# == Class: datastore::pcapture
#
class datastore::pcapture (
  Boolean              $enabled        = true,
  Stdlib::Absolutepath $cronjob_script = '/usr/local/bin/upload-pcapture-octo.sh',
  String               $data_user      = $datastore::data_user,
  String               $data_group     = $datastore::data_group,

) {
  include datastore
  $ensure = $enabled ? {
    true    => 'present',
    default => 'absent',
  }
  file { "${datastore::data}/pcapture":
    ensure => directory,
    owner  => $data_user,
    group  => $data_group,
  }
  file {$cronjob_script:
    ensure => $ensure,
    mode   => '0755',
    source => "puppet:///modules/datastore/${cronjob_script}",;
  }
  cron { 'upload-pcapture-octo':
    ensure  => $ensure,
    command => "/usr/bin/flock -n /var/lock/upload-pcapture-octo.lock ${cronjob_script}",
    user    => $data_user,
    minute  => '*/10',
    require => [
      File["${datastore::data}/pcapture"],
      File[$datastore::upload_script],
      File[$cronjob_script],
    ],
  }
}
