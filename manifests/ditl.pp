# == Class: datastore::ditl
#
class datastore::ditl (
  String               $upload_key,
  String               $upload_user,
  Boolean              $clean_known_hosts  = false,
  String               $data_user          = 'pcapture',
  Boolean              $enabled            = true,
  Stdlib::Absolutepath $pcap_base_dir      = '/opt/volume1/cbor',
  String               $pattern            = '*.{bz2,xz}',
  Stdlib::Fqdn         $upload_host        = 'capture.ditl.dns-oarc.net',
  Stdlib::Absolutepath $upload_key_file    = '/home/pcapture/.ssh/oarc_id_rsa',
) {
  $ensure = $enabled ? {
    true    => 'present',
    default => 'absent',
  }
  file {'/usr/local/bin/ditl_upload':
    ensure  => $ensure,
    mode    => '0755',
    content => template('datastore/usr/local/bin/ditl_upload.erb');
  }
  file {'/usr/local/bin/ditl_retry':
    ensure  => $ensure,
    mode    => '0755',
    content => template('datastore/usr/local/bin/ditl_retry.erb');
  }
  file{$upload_key_file:
    ensure  => $ensure,
    mode    => '0600',
    owner   => $data_user,
    content => $upload_key;
  }
  cron { 'ditl_upload':
    ensure  => $ensure,
    command => '/usr/local/bin/ditl_upload',
    user    => $data_user,
    minute  => '*/10',
    require => File['/usr/local/bin/ditl_upload'];
  }
  cron { 'ditl_retry':
    ensure  => $ensure,
    command => '/usr/local/bin/ditl_retry',
    user    => $data_user,
    minute  => '0',
    require => File['/usr/local/bin/ditl_retry'];
  }
}
