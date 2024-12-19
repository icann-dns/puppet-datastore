# @summary Configure the CBOR data store
# @param enabled Whether the CBOR data store should be enabled
# @param prep_script Path to the script that prepares the data for upload
# @param cronjob_script Path to the script that syncs and uploads the data
# @param data_user User that owns the data
# @param data_group Group that owns the data

#
class datastore::cbor (
  Boolean                   $enabled          = true,
  Stdlib::Absolutepath      $prep_script      = '/usr/local/bin/prep-upload.sh',
  Stdlib::Absolutepath      $cronjob_script   = '/usr/local/bin/sync-and-upload-octo.sh',
  String                    $data_user        = $datastore::data_user,
  String                    $data_group       = $datastore::data_group,
) {
  include datastore

  file { "${datastore::data}/outgoing_octo_cbor":
    ensure => directory,
    owner  => $data_user,
    group  => $data_group,
  }
  file {
    default:
      ensure => stdlib::ensure($enabled, 'file'),
      mode   => '0755',
      owner  => $data_user;
    $prep_script:
      source => "puppet:///modules/datastore/${prep_script}";
    $cronjob_script:
      source => "puppet:///modules/datastore/${cronjob_script}",
  }
  cron { 'upload-octo':
    ensure  => $enabled.bool2str('present', 'absent'),
    command => "/usr/bin/flock -n /var/lock/upload-octo.lock ${cronjob_script}",
    user    => $data_user,
    minute  => '*/5',
    require => File[
      "${datastore::data}/outgoing_octo_cbor",
      $datastore::upload_script,
      $prep_script,
      $cronjob_script
    ],
  }
}
