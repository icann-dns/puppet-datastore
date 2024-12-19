# @summary Configure DITL upload
# @param upload_key SSH private key for the upload
# @param upload_user User to upload as
# @param clean_known_hosts Whether to clean the known_hosts file
# @param data_user User that owns the data
# @param enabled Whether the DITL upload should be enabled
# @param pcap_base_dir Base directory for the PCAP files
# @param pattern Pattern to match PCAP files
# @param upload_host Host to upload to
# @param upload_key_file Path to the SSH private key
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
  file {
    default:
      ensure => stdlib::ensure($enabled, 'file'),
      mode   => '0755';
    '/usr/local/bin/ditl_upload':
      content => template('datastore/usr/local/bin/ditl_upload.erb');
    '/usr/local/bin/ditl_retry':
      content => template('datastore/usr/local/bin/ditl_retry.erb');
  }
  file { $upload_key_file:
    ensure  => stdlib::ensure($enabled, 'file'),
    mode    => '0600',
    owner   => $data_user,
    content => $upload_key;
  }
  $cron_ensure = $enabled.bool2str('present', 'absent')
  cron { 'ditl_upload':
    ensure  => $cron_ensure,
    command => '/usr/local/bin/ditl_upload',
    user    => $data_user,
    minute  => '*/10',
    require => File['/usr/local/bin/ditl_upload'];
  }
  cron { 'ditl_retry':
    ensure  => $cron_ensure,
    command => '/usr/local/bin/ditl_retry',
    user    => $data_user,
    minute  => '0',
    require => File['/usr/local/bin/ditl_retry'];
  }
}
