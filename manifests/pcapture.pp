# == Class: datastore::pcapture
#
class datastore::pcapture (
  Boolean              $enabled       = true,
  Stdlib::Absolutepath $upload_script = '/usr/local/bin/upload-pcapture-octo.sh',
  String               $data_user     = 'pcapture',
) {
  $ensure = $enabled ? {
    true    => 'present',
    default => 'absent',
  }
  file {$upload_script:
    ensure => $ensure,
    mode   => '0755',
    source => "puppet:///modules/datastore/${upload_script}",;
  }
  cron { 'upload-pcapture-octo':
    ensure  => $ensure,
    command => "/usr/bin/flock -n /var/lock/upload-pcapture-octo.lock ${upload_script}",
    user    => $data_user,
    minute  => '*/10',
    require => File[$upload_script];
  }
}
