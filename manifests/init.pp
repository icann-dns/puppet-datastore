# == Class: datastore
#
class datastore (
  String                    $ssh_key,
  Stdlib::Absolutepath      $data             = '/opt/volume1',
  Stdlib::Absolutepath      $upload_script    = '/usr/local/bin/filesync-upload.sh',
  String                    $data_user        = 'pcapture',
  String                    $data_group       = 'pcapture',
  Stdlib::Absolutepath      $ssh_key_dir      = "/home/${data_user}/.ssh/",
  Stdlib::Absolutepath      $ssh_key_file     = "${ssh_key_dir}/OCTO.rsa",
  Boolean                   $logrotate_enable = true,
  Integer[1,100]            $logrotate_rotate = 5,
  String                    $logrotate_size   = '100M',
  Stdlib::Absolutepath      $log_file         = '/var/log/upload-octo.log',
) {
  file { $data:
    ensure => directory,
    mode   => '0775',
    group  => $data_group,
  }
  file {$ssh_key_dir:
    ensure => directory,
    mode   => '0600',
    source => $ssh_key_dir,
    owner  => $data_user,
    group  => $data_group,
  }
  file {$ssh_key_file:
    ensure  => $ensure,
    mode    => '0600',
    content => $ssh_key,
    owner   => $data_user,
    group   => $data_group,
  }
  file {$upload_script:
    ensure => present,
    source => "puppet:///modules/datastore/${upload_script}",
    mode   => '0755',
    owner  => $data_user,
  }
  file {$log_file:
    ensure => present,
    mode   => '0664',
    owner  => $data_user,
    group  => $data_group,
  }
  if $logrotate_enable and $::kernel != 'FreeBSD' {
    logrotate::rule { 'datastore':
    path        => $log_file,
    rotate      => $logrotate_rotate,
    size        => $logrotate_size,
    compress    => true,
    create_mode => '0644',
    create      => true,
    }
  }
}
