# == Class: datastore::cbor
#
class datastore::cbor (
  Boolean                   $enabled          = true,
  Stdlib::Absolutepath      $prep_script      = '/usr/local/bin/prep-upload.sh',
  Stdlib::Absolutepath      $cronjob_script   = '/usr/local/bin/sync-and-upload-octo.sh',
  String                    $data_user        = $datastore::data_user,
  String                    $data_group       = $datastore::data_group,
) {
  include datastore
  $ensure = $enabled ? {
    true    => 'present',
    default => 'absent',
  }
  file { "${datastore::data}/outgoing_octo_cbor":
    ensure => directory,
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
  cron {'upload-octo':
    ensure  => $ensure,
    command => "/usr/bin/flock -n /var/lock/upload-octo.lock ${cronjob_script}",
    user    => $data_user,
    minute  => '*/5',
    require => [
      File["${datastore::data}/outgoing_octo_cbor"],
      File[$datastore::upload_script],
      File[$prep_script],
      File[$cronjob_script],
    ],
  }
}
