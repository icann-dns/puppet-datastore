# == Class: datastore
#
class datastore(
  String                    $ssh_key,
  Enum['present', 'absent'] $ensure           = present,
  Stdlib::Absolutepath      $data             = '/opt/volume1',
  Stdlib::Absolutepath      $prep_script      = '/usr/local/bin/prep-upload.sh',
  Stdlib::Absolutepath      $upload_script    = '/usr/local/bin/filesync-upload.sh',
  Stdlib::Absolutepath      $cronjob_script   = '/usr/local/bin/sync-and-upload-octo.sh',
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
  file { "${data}/outgoing_octo_cbor":
    ensure => directory,
    mode   => '0775',
    owner  => $data_user,
    group  => $data_group,
  }
# commenting out as it would not work on ubuntu 14 due to bug, replaced with /etc/rc.local
#  mount {$data:
#    ensure  => mounted,
#    atboot  => false,
#    device  => '/dev/mapper/volume1-part1',
#    fstype  => 'ext4',
#    require => File[$data],
#  }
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
  file {$prep_script:
    ensure => present,
    source => "puppet:///modules/datastore/${prep_script}",
    mode   => '0755',
    owner  => $data_user,
  }
  file {$upload_script:
    ensure => present,
    source => "puppet:///modules/datastore/${upload_script}",
    mode   => '0755',
    owner  => $data_user,
  }
  file {$cronjob_script:
    ensure => present,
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
      File[$upload_script],
      File[$cronjob_script],
      File[$ssh_key_file],
    ],
  }
  if $logrotate_enable and $::kernel != 'FreeBSD' {
    logrotate::rule { 'upload-octo':
    path        => $log_file,
    rotate      => $logrotate_rotate,
    size        => $logrotate_size,
    compress    => true,
    create_mode => '0644',
    create      => true,
    }
  }
}
