# @summary Configure the data store
# @param ssh_key SSH private key for the upload
# @param data Base directory for the data
# @param upload_script Path to the script that syncs and uploads the data
# @param data_user User that owns the data
# @param data_group Group that owns the data
# @param ssh_key_dir Directory for the SSH key
# @param ssh_key_file Path to the SSH private key
# @param logrotate_enable Whether to enable log rotation
# @param logrotate_rotate Number of log files to keep
# @param logrotate_size Maximum size of the log file
# @param log_file Path to the log file
#
class datastore (
  String               $ssh_key,
  Stdlib::Absolutepath $data             = '/opt/volume1',
  Stdlib::Absolutepath $upload_script    = '/usr/local/bin/filesync-upload.sh',
  String               $data_user        = 'pcapture',
  String               $data_group       = 'pcapture',
  Stdlib::Absolutepath $ssh_key_dir      = "/home/${data_user}/.ssh/",
  Stdlib::Absolutepath $ssh_key_file     = "${ssh_key_dir}/OCTO.rsa",
  Boolean              $logrotate_enable = true,
  Integer[1,100]       $logrotate_rotate = 5,
  String               $logrotate_size   = '100M',
  Stdlib::Absolutepath $log_file         = '/var/log/upload-octo.log',
) {
  file { $ssh_key_dir:
    ensure => directory,
    mode   => '0600',
    source => $ssh_key_dir,
    owner  => $data_user,
    group  => $data_group,
  }
  file { $ssh_key_file:
    ensure  => file,
    mode    => '0600',
    content => $ssh_key,
    owner   => $data_user,
    group   => $data_group,
  }
  file { $upload_script:
    ensure => file,
    source => "puppet:///modules/datastore/${upload_script}",
    mode   => '0755',
    owner  => $data_user,
  }
  file { $log_file:
    ensure => file,
    mode   => '0664',
    owner  => $data_user,
    group  => $data_group,
  }
  logrotate::rule { 'upload-octo':
    path        => $log_file,
    rotate      => $logrotate_rotate,
    size        => $logrotate_size,
    compress    => true,
    create_mode => '0644',
    create      => true,
  }
}
