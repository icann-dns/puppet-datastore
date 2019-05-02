require 'spec_helper'

describe 'datastore::ditl' do
  let(:node) { 'datastore::ditl.example.com' }
  let(:params) do
    {
      upload_key: 'SECRET',
      upload_user: 'foobar',
      # clean_known_hosts: false,
      # data_user: "pcapture",
      # enabled: true,
      # pcap_base_dir: "/opt/volume1/cbor",
      # pattern: "*.{bz2,xz}",
      # upload_host: "capture.ditl.dns-oarc.net",
      # upload_key_file: "/home/pcapture/.ssh/oarc_id_rsa",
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
          is_expected.to contain_file('/usr/local/bin/ditl_upload').with(
            ensure: 'present',
            mode: '0755',
          ).with_content(
            %r{PCAP_BASE_DIR=/opt/volume1/cbor},
          ).without_content(
            %r{ssh-keygen -f "/home/pcapture/.ssh/known_hosts" -R capture.ditl.dns-oarc.net},
          ).with_content(
            %r{-i /home/pcapture/.ssh/oarc_id_rsa},
          ).with_content(
            %r{foobar@capture.ditl.dns-oarc.net},
          ).with_content(
            %r{find \$\{PCAP_BASE_DIR\} -type f -name \*\.\{bz2,xz\}},
          )
        end
        it do
          is_expected.to contain_file('/usr/local/bin/ditl_retry').with(
            ensure: 'present',
            mode: '0755',
          ).with_content(
            %r{PCAP_BASE_DIR=/opt/volume1/cbor},
          )
        end
        it do
          is_expected.to contain_file('/home/pcapture/.ssh/oarc_id_rsa').with(
            ensure: 'present',
            mode: '0600',
            owner: 'pcapture',
            content: 'SECRET',
          )
        end
        it do
          is_expected.to contain_cron('ditl_upload').with(
            ensure: 'present',
            command: '/usr/local/bin/ditl_upload',
            user: 'pcapture',
            minute: '*/10',
            require: 'File[/usr/local/bin/ditl_upload]',
          )
        end
        it do
          is_expected.to contain_cron('ditl_retry').with(
            ensure: 'present',
            command: '/usr/local/bin/ditl_retry',
            user: 'pcapture',
            minute: '0',
            require: 'File[/usr/local/bin/ditl_retry]',
          )
        end
      end
      describe 'Change Defaults' do
        context 'upload_user' do
          before(:each) { params.merge!(upload_user: 'bob') }
          it { is_expected.to compile }
          it do
            is_expected.to contain_file('/usr/local/bin/ditl_upload').with_content(
              %r{bob@capture.ditl.dns-oarc.net},
            )
          end
        end
        context 'clean_known_hosts' do
          before(:each) { params.merge!(clean_known_hosts: true) }
          it { is_expected.to compile }
          it do
            is_expected.to contain_file(
              '/usr/local/bin/ditl_upload',
            ).with_content(
              %r{ssh-keygen -f "/home/pcapture/.ssh/known_hosts" -R capture.ditl.dns-oarc.net},
            )
          end
        end
        context 'pcap_base_dir' do
          before(:each) { params.merge!(pcap_base_dir: '/foo/bar') }
          it { is_expected.to compile }
          it do
            is_expected.to contain_file('/usr/local/bin/ditl_upload').with_content(
              %r{PCAP_BASE_DIR=/foo/bar},
            )
          end
          it do
            is_expected.to contain_file('/usr/local/bin/ditl_retry').with_content(
              %r{PCAP_BASE_DIR=/foo/bar},
            )
          end
        end
        context 'pattern' do
          before(:each) { params.merge!(pattern: 'foobar') }
          it { is_expected.to compile }
          it do
            is_expected.to contain_file('/usr/local/bin/ditl_upload').with_content(
              %r{find \$\{PCAP_BASE_DIR\} -type f -name foobar},
            )
          end
          it do
            is_expected.to contain_file('/usr/local/bin/ditl_retry').with_content(
              %r{find \$\{PCAP_BASE_DIR\} -type f -name foobar},
            )
          end
        end
        context 'upload_host' do
          before(:each) { params.merge!(upload_host: 'foo.bar') }
          it { is_expected.to compile }
          it do
            is_expected.to contain_file('/usr/local/bin/ditl_upload').with_content(
              %r{foobar\@foo.bar},
            )
          end
        end
      end
      describe 'check bad type' do
        context 'upload_key' do
          before(:each) { params.merge!(upload_key: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'upload_user' do
          before(:each) { params.merge!(upload_user: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'clean_known_hosts' do
          before(:each) { params.merge!(clean_known_hosts: 'foobar') }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'data_user' do
          before(:each) { params.merge!(data_user: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'enabled' do
          before(:each) { params.merge!(enabled: 'foobar') }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'pcap_base_dir' do
          before(:each) { params.merge!(pcap_base_dir: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'pattern' do
          before(:each) { params.merge!(pattern: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'upload_host' do
          before(:each) { params.merge!(upload_host: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'upload_key_file' do
          before(:each) { params.merge!(upload_key_file: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
      end
    end
  end
end
