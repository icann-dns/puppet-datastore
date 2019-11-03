# == Class: datastore::cbor
#
class datastore::cbor (
  Boolean                   $enabled          = true,
  Stdlib::Absolutepath      $prep_script      = '/usr/local/bin/prep-upload.sh',
  Stdlib::Absolutepath      $cronjob_script   = '/usr/local/bin/sync-and-upload-octo.sh',
  String                    $data_user        = $datastore::data_user,
  String                    $data_group       = $datastore::data_group,
) {
  $ensure = $enabled ? {
    true    => 'present',
    default => 'absent',
  }
  file { "${datastore::data}/outgoing_octo_cbor":
    ensure => directory,
    mode   => '0775',
    owner  => $data_user,
    group  => $data_group,
  }
  file {$prep_script:
    ensure => $ensure,
    source => "puppet:///modules/datastore/${prep_script}",
    mode   => '0755',
    owner  => $data_user,
  }
  file {$cronjob_script:
    ensure => $ensure,
    source => "puppet:///modules/datastore/${cronjob_script}",
    mode   => '0755',
    owner  => $data_user,
  }
  file {$log_file:
    ensure => present,
    mode   => '0664',
    owner  => $data_user,
    group  => $data_group,
  }
  cron {'upload-octo':
    ensure  => $ensure,
    command => "/usr/bin/flock -n /var/lock/upload-octo.lock ${cronjob_script}",
    user    => $data_user,
    minute  => '*/5',
    require => [
      File[$prep_script],
      File[$cronjob_script],
      File[$datastore::upload_script],
    ],
  }
}
