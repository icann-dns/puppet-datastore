require 'spec_helper'

describe 'datastore' do
  let(:node) { 'datastore.example.com' }
  let(:params) do
    {
      ssh_key: 'SECRET',
      # ensure: "present",
      # data: "/opt/volume1",
      # prep_script: "/usr/local/bin/prep-upload.sh",
      # upload_script: "/usr/local/bin/filesync-upload.sh",
      # cronjob_script: "/usr/local/bin/sync-and-upload-octo.sh",
      # data_user: "pcapture",
      # data_group: "pcapture",
      # ssh_key_dir: "/home/pcapture/.ssh/",
      # ssh_key_file: "/home/pcapture/.ssh//OCTO.rsa",
      # logrotate_enable: true,
      # logrotate_rotate: "5",
      # logrotate_size: "100M",
      # log_file: "/var/log/upload-octo.log",
    }
  end

  # Puppet::Util::Log.level = :debug
  # Puppet::Util::Log.newdestination(:console)
  # This will need to get moved
  # it { pp catalogue.resources }
  on_supported_os.each do |os, facts|
    context "on #{os}" do
      let(:facts) { facts }

      describe 'check default config' do
        it { is_expected.to compile.with_all_deps }
        it do
          is_expected.to contain_file('/opt/volume1').with(
            ensure: 'directory',
            mode: '0775',
            group: 'pcapture',
          )
        end
        it do
          is_expected.to contain_file('/home/pcapture/.ssh/').with(
            ensure: 'directory',
            mode: '0600',
            source: '/home/pcapture/.ssh/',
            owner: 'pcapture',
            group: 'pcapture',
          )
        end
        it do
          is_expected.to contain_file('/home/pcapture/.ssh//OCTO.rsa').with(
            ensure: 'present',
            mode: '0600',
            content: 'SECRET',
            owner: 'pcapture',
            group: 'pcapture',
          )
        end
        it do
          is_expected.to contain_file('/usr/local/bin/prep-upload.sh').with(
            ensure: 'present',
            source: 'puppet:///modules/datastore//usr/local/bin/prep-upload.sh',
            mode: '0755',
            owner: 'pcapture',
          )
        end
        it do
          is_expected.to contain_file('/usr/local/bin/filesync-upload.sh').with(
            ensure: 'present',
            source: 'puppet:///modules/datastore//usr/local/bin/filesync-upload.sh',
            mode: '0755',
            owner: 'pcapture',
          )
        end
        it do
          is_expected.to contain_file('/usr/local/bin/sync-and-upload-octo.sh').with(
            ensure: 'present',
            source: 'puppet:///modules/datastore//usr/local/bin/sync-and-upload-octo.sh',
            mode: '0755',
            owner: 'pcapture',
          )
        end
        it do
          is_expected.to contain_file('/var/log/upload-octo.log').with(
            ensure: 'present',
            mode: '0664',
            owner: 'pcapture',
            group: 'pcapture',
          )
        end
        it do
          is_expected.to contain_cron('upload-octo').with(
            ensure: 'present',
            command: '/usr/bin/flock -n /var/lock/upload-octo.lock /usr/local/bin/sync-and-upload-octo.sh',
            user: 'pcapture',
            minute: '*/5',
          )
        end
        it do
          is_expected.to contain_logrotate__rule('upload-octo').with(
            path: '/var/log/upload-octo.log',
            rotate: '5',
            size: '100M',
            compress: true,
            create_mode: '0644',
            create: true,
          )
        end
      end
      describe 'Change Defaults' do
        context 'ensure' do
          before(:each) { params.merge!(ensure: 'absent') }
          it { is_expected.to compile }
          it { is_expected.to contain_cron('upload-octo').with_ensure('absent') }
          it do
            is_expected.to contain_file(
              '/home/pcapture/.ssh//OCTO.rsa',
            ).with_ensure('absent')
          end
        end
      end
      describe 'check bad type' do
        context 'ssh_key' do
          before(:each) { params.merge!(ssh_key: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'ensure' do
          before(:each) { params.merge!(ensure: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'data' do
          before(:each) { params.merge!(data: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'prep_script' do
          before(:each) { params.merge!(prep_script: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'upload_script' do
          before(:each) { params.merge!(upload_script: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'cronjob_script' do
          before(:each) { params.merge!(cronjob_script: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'data_user' do
          before(:each) { params.merge!(data_user: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'data_group' do
          before(:each) { params.merge!(data_group: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'ssh_key_dir' do
          before(:each) { params.merge!(ssh_key_dir: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'ssh_key_file' do
          before(:each) { params.merge!(ssh_key_file: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'logrotate_enable' do
          before(:each) { params.merge!(logrotate_enable: 'foobar') }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'logrotate_rotate' do
          before(:each) { params.merge!(logrotate_rotate: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'logrotate_size' do
          before(:each) { params.merge!(logrotate_size: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'log_file' do
          before(:each) { params.merge!(log_file: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
      end
    end
  end
end
