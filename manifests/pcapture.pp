# @summary Configure the PCAP data store
# @param enabled Whether the PCAP data store should be enabled
# @param cronjob_script Path to the script that syncs and uploads the data
# @param data_user User that owns the data
# @param data_group Group that owns the data
#
class datastore::pcapture (
  Boolean              $enabled        = true,
  Stdlib::Absolutepath $cronjob_script = '/usr/local/bin/upload-pcapture-octo.sh',
  String               $data_user      = $datastore::data_user,
  String               $data_group     = $datastore::data_group,

) {
  $ensure = $enabled ? {
    true    => 'present',
    default => 'absent',
  }
  file { "${datastore::data}/pcapture":
    ensure => directory,
    owner  => $data_user,
    group  => $data_group,
  }
  file { $cronjob_script:
    ensure => stdlib::ensure($enabled, 'file'),
    mode   => '0755',
    source => "puppet:///modules/datastore/${cronjob_script}",;
  }
  cron { 'upload-pcapture-octo':
    ensure  => $enabled.bool2str('present', 'absent'),
    command => "/usr/bin/flock -n /var/lock/upload-pcapture-octo.lock ${cronjob_script}",
    user    => $data_user,
    minute  => '*/10',
    require => File[
      "${datastore::data}/pcapture",
      $datastore::upload_script,
      $cronjob_script,
    ],
  }
}
