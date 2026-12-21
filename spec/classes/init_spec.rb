# frozen_string_literal: true

require 'spec_helper'

describe 'systemd' do
  context 'supported operating systems' do
    on_supported_os.each do |os, facts|
      context "on #{os}" do
        let(:facts) { facts }

        it {
          is_expected.to compile.with_all_deps
          is_expected.to create_class('systemd')
          is_expected.to contain_class('systemd::journald')
          is_expected.to contain_service('systemd-journald')
          is_expected.to have_ini_setting_resource_count(0)
          is_expected.not_to contain_class('systemd::machine_info')
          is_expected.not_to contain_service('systemd-resolved')
          is_expected.not_to contain_service('systemd-networkd')
          is_expected.not_to contain_service('systemd-timesyncd')
          is_expected.not_to contain_package('systemd-networkd')
          is_expected.not_to contain_package('systemd-timesyncd')
          is_expected.not_to contain_package('systemd-resolved')
          is_expected.not_to contain_package('systemd-container')
          is_expected.not_to contain_package('util-linux')
          is_expected.not_to contain_class('systemd::coredump')
          is_expected.not_to contain_class('systemd::oomd')
          is_expected.not_to contain_exec('systemctl set-default multi-user.target')
        }

        context 'when enabling resolved and networkd' do
          let(:params) do
            {
              manage_resolved: true,
              manage_networkd: true,
            }
          end

          it {
            is_expected.to contain_service('systemd-resolved').with_ensure('running')
            is_expected.to contain_service('systemd-resolved').with_enable(true)
            is_expected.to contain_file('/etc/resolv.conf').with_ensure('symlink')
            is_expected.not_to contain_exec('restore_resolv.conf_if_possible')
            is_expected.to contain_service('systemd-networkd').with_ensure('running')
            is_expected.to contain_service('systemd-networkd').with_enable(true)
            is_expected.not_to contain_file('/etc/systemd/network')
            is_expected.to contain_systemd__manage_dropin('synthesize_hostname.conf').with_ensure('absent')
          }

          if facts[:os]['family'] == 'RedHat'
            it { is_expected.to contain_package('systemd-networkd') }
          else
            it { is_expected.not_to contain_package('systemd-networkd') }

          end

          if (facts[:os]['family'] == 'RedHat' && facts[:os]['release']['major'] != '8') || (facts[:os]['name'] == 'Debian' && facts[:os]['release']['major'].to_i >= 12) || (facts[:os]['name'] == 'Ubuntu' && facts[:os]['release']['major'].to_i >= 24)
            it { is_expected.to contain_package('systemd-resolved') }
          else
            it { is_expected.not_to contain_package('systemd-resolved') }
          end

          if facts[:os]['family'] == 'Debian'
            %w[
              myhostname
              resolve
              systemd
            ].each do |pkg|
              it { is_expected.to contain_package("libnss-#{pkg}") }
            end
          end

          context 'with manage_resolv_conf false' do
            let(:params) { super().merge(manage_resolv_conf: false) }

            it { is_expected.not_to contain_file('/etc/resolv.conf') }
          end

          context 'with manage_resolv_conf true' do
            let(:params) { super().merge(manage_resolv_conf: true) }

            it { is_expected.to contain_file('/etc/resolv.conf') }
          end

          context 'when configuring networkd' do
            let(:params) do
              super().merge(
                speed_meter: true,
                ipv6_forwarding: true,
                use_domains: true,
              )
            end

            %w[
              speed_meter
              ipv6_forwarding
              use_domains
            ].each do |setting|
              it do
                is_expected.to contain_ini_setting(setting).with(
                  path: '/etc/systemd/networkd.conf',
                  section: 'Network',
                  value: 'true',
                ).that_notifies('Service[systemd-networkd]')
              end
            end
          end
        end

        context 'when resolved_ensure is stopped' do
          let(:params) do
            {
              manage_resolved: true,
              resolved_ensure: 'stopped',
            }
          end

          it {
            is_expected.to contain_service('systemd-resolved').with_ensure('stopped')
            is_expected.to contain_service('systemd-resolved').with_enable(false)
            is_expected.not_to contain_file('/etc/resolv.conf')
            is_expected.to contain_exec('restore_resolv.conf_if_possible')
          }

          context 'with manage_resolv_conf false' do
            let(:params) { super().merge(manage_resolv_conf: false) }

            it {
              is_expected.not_to contain_file('/etc/resolv.conf')
              is_expected.not_to contain_exec('restore_resolv.conf_if_possible')
            }
          end

          context 'with manage_resolv_conf true' do
            let(:params) { super().merge(manage_resolv_conf: true) }

            it {
              is_expected.not_to contain_file('/etc/resolv.conf')
              is_expected.to contain_exec('restore_resolv.conf_if_possible')
            }
          end
        end

        context 'when enabling resolved with DNS values (string)' do
          let(:params) do
            {
              manage_resolved: true,
              dns: '8.8.8.8 8.8.4.4',
              fallback_dns: '2001:4860:4860::8888 2001:4860:4860::8844',
            }
          end

          it {
            is_expected.to contain_service('systemd-resolved').with_ensure('running')
            is_expected.to contain_service('systemd-resolved').with_enable(true)
            is_expected.to contain_ini_setting('dns')
            is_expected.to contain_ini_setting('fallback_dns')
            is_expected.not_to contain_ini_setting('domains')
            is_expected.not_to contain_ini_setting('multicast_dns')
            is_expected.not_to contain_ini_setting('llmnr')
            is_expected.not_to contain_ini_setting('dnssec')
            is_expected.not_to contain_ini_setting('dnsovertls')
            is_expected.not_to contain_ini_setting('cache')
            is_expected.not_to contain_ini_setting('dns_stub_listener')
          }
        end

        context 'when enabling resolved with DNS values (array)' do
          let(:params) do
            {
              manage_resolved: true,
              dns: ['8.8.8.8', '8.8.4.4'],
              fallback_dns: ['2001:4860:4860::8888', '2001:4860:4860::8844'],
            }
          end

          it {
            is_expected.to contain_service('systemd-resolved').with_ensure('running')
            is_expected.to contain_service('systemd-resolved').with_enable(true)
            is_expected.to contain_ini_setting('dns')
            is_expected.to contain_ini_setting('fallback_dns')
            is_expected.not_to contain_ini_setting('domains')
            is_expected.not_to contain_ini_setting('multicast_dns')
            is_expected.not_to contain_ini_setting('llmnr')
            is_expected.not_to contain_ini_setting('dnssec')
            is_expected.not_to contain_ini_setting('dnsovertls')
            is_expected.not_to contain_ini_setting('cache')
            is_expected.not_to contain_ini_setting('dns_stub_listener')
          }
        end

        context 'when setting dns_stub_listener to absent' do
          let(:params) do
            {
              manage_resolved: true,
              dns: ['8.8.8.8', '8.8.4.4'],
              fallback_dns: ['2001:4860:4860::8888', '2001:4860:4860::8844'],
              dns_stub_listener: 'absent',
            }
          end

          it {
            is_expected.to contain_service('systemd-resolved').with_ensure('running')
            is_expected.to contain_service('systemd-resolved').with_enable(true)
            is_expected.to contain_ini_setting('dns_stub_listener').with_ensure('absent')
          }
        end

        context 'when setting dns_stub_listener_extra to absent' do
          let(:params) do
            {
              manage_resolved: true,
              dns: ['8.8.8.8', '8.8.4.4'],
              fallback_dns: ['2001:4860:4860::8888', '2001:4860:4860::8844'],
              dns_stub_listener_extra: 'absent',
            }
          end

          it {
            is_expected.to contain_service('systemd-resolved').with_ensure('running')
            is_expected.to contain_service('systemd-resolved').with_enable(true)
            is_expected.to contain_ini_setting('dns_stub_listener_extra').with_ensure('absent')
          }
        end

        context 'when enabling resolved with DNS values (full)' do
          let(:params) do
            {
              manage_resolved: true,
              dns: ['8.8.8.8', '8.8.4.4'],
              fallback_dns: ['2001:4860:4860::8888', '2001:4860:4860::8844'],
              domains: ['2001:4860:4860::8888', '2001:4860:4860::8844'],
              llmnr: true,
              multicast_dns: false,
              dnssec: false,
              dnsovertls: 'no',
              cache: true,
              dns_stub_listener: 'udp',
              dns_stub_listener_extra: ['192.0.2.1', '2001:db8::1'],
            }
          end

          it {
            is_expected.to contain_service('systemd-resolved').with_ensure('running')
            is_expected.to contain_service('systemd-resolved').with_enable(true)
            is_expected.to contain_ini_setting('dns')
            is_expected.to contain_ini_setting('fallback_dns')
            is_expected.to contain_ini_setting('domains')
            is_expected.to contain_ini_setting('multicast_dns')
            is_expected.to contain_ini_setting('llmnr')
            is_expected.to contain_ini_setting('dnssec')
            is_expected.to contain_ini_setting('dnsovertls')
          }

          it {
            expect(subject).to contain_ini_setting('cache').with(
              path: '/etc/systemd/resolved.conf',
              value: 'yes',
            )
          }

          it { is_expected.to contain_ini_setting('dns_stub_listener').with_ensure('present') }

          it {
            is_expected.to contain_ini_setting('dns_stub_listener_extra')
              .with_value(['192.0.2.1', '2001:db8::1'])
              .with_ensure('present')
          }
        end

        context 'when enabling resolved with MulticastDNS enabled' do
          let(:params) do
            {
              manage_resolved: true,
              multicast_dns: true,
            }
          end

          it {
            is_expected.to contain_service('systemd-resolved').with_ensure('running')
            is_expected.to contain_service('systemd-resolved').with_enable(true)
          }

          it do
            is_expected.to contain_ini_setting('multicast_dns').with(
              path: '/etc/systemd/resolved.conf',
              value: 'yes',
            )
          end

          case [facts[:os]['name'], facts[:os]['release']['major']]
          when %w[Debian 13], ['Ubuntu', '26.04'] # switch to family case once old debian, ubuntu gone
            it do
              is_expected.to contain_file('/etc/systemd/resolved.conf.d').with(
                ensure: 'directory',
                owner: 'root',
                group: 'root',
                mode: '0755',
              )
              is_expected.to contain_systemd__resolved__dropin_file('00-disable-mdns.conf')
              is_expected.to contain_file('/etc/systemd/resolved.conf.d/00-disable-mdns.conf')
                .that_notifies('Service[systemd-resolved]')
            end
          else
            it do
              is_expected.not_to contain_file('/etc/systemd/resolved.conf.d')
              is_expected.not_to contain_file('/etc/systemd/resolved.conf.d/00-disable-mdns.conf')
            end
          end
        end

        context 'when enabling resolved with no-negative cache variant' do
          let(:params) do
            {
              manage_resolved: true,
              cache: 'no-negative',
            }
          end

          it {
            is_expected.to contain_service('systemd-resolved').with_ensure('running')
            is_expected.to contain_service('systemd-resolved').with_enable(true)
            expect(subject).to contain_ini_setting('cache').with(
              path: '/etc/systemd/resolved.conf',
              value: 'no-negative',
            )
          }
        end

        context 'when enabling resolved with false cache variant' do
          let(:params) do
            {
              manage_resolved: true,
              cache: false,
            }
          end

          it {
            is_expected.to contain_service('systemd-resolved').with_ensure('running')
            is_expected.to contain_service('systemd-resolved').with_enable(true)

            expect(subject).to contain_ini_setting('cache').with(
              path: '/etc/systemd/resolved.conf',
              value: 'no',
            )
          }
        end

        context 'when resolved_synthesize_hostname true' do
          let(:params) do
            {
              manage_resolved: true,
              resolved_synthesize_hostname: true,
            }
          end

          it {
            is_expected.to contain_systemd__manage_dropin('synthesize_hostname.conf').with(
              {
                ensure: 'present',
                service_entry: { 'Environment' => 'SYSTEMD_RESOLVED_SYNTHESIZE_HOSTNAME=1' },
              },
            )
          }
        end

        context 'when resolved_synthesize_hostname false' do
          let(:params) do
            {
              manage_resolved: true,
              resolved_synthesize_hostname: false,
            }
          end

          it {
            is_expected.to contain_systemd__manage_dropin('synthesize_hostname.conf').with(
              {
                ensure: 'present',
                unit: 'systemd-resolved.service',
                service_entry: { 'Environment' => 'SYSTEMD_RESOLVED_SYNTHESIZE_HOSTNAME=0' },
              },
            )
          }
        end

        context 'when resolved_use_etc_conf is false' do
          let(:params) do
            {
              manage_resolved: true,
              dns: ['8.8.8.8', '8.8.4.4'],
              resolved_use_etc_conf: false,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.not_to contain_ini_setting('dns')
          }
        end

        context 'when resolved_purge_dropin_dirs is true' do
          let(:pre_condition) do
            'systemd::resolved::dropin_file { "test.conf": content => "[Resolve]\nDNS=8.8.8.8\n" }'
          end
          let(:params) do
            {
              manage_resolved: true,
              resolved_purge_dropin_dirs: true,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_file('/etc/systemd/resolved.conf.d').with_purge(true).with_recurse(true)
          }
        end

        context 'with alternate target' do
          let(:params) do
            {
              default_target: 'example.target',
            }
          end

          it {
            is_expected.to contain_exec('systemctl set-default example.target')
            is_expected.not_to contain_service('example.target')
          }
        end

        context 'when enabling oomd without settings' do
          let(:params) do
            {
              manage_oomd: true,
            }
          end

          it {
            is_expected.to contain_service('systemd-oomd').with_ensure('running')
            is_expected.to contain_service('systemd-oomd').with_enable(true)
          }
        end

        context 'when enabling oomd with oomd_ensure set to stopped' do
          let(:params) do
            {
              manage_oomd: true,
              oomd_ensure: 'stopped',
            }
          end

          it {
            is_expected.to contain_service('systemd-oomd').with_ensure('stopped')
            is_expected.to contain_service('systemd-oomd').with_enable(true)
          }
        end

        context 'when enabling oomd with settings' do
          let(:params) do
            {
              manage_oomd: true,
              oomd_settings: {
                'SwapUsedLimit' => '10‰',
                'DefaultMemoryPressureLimit' => '10%',
                'DefaultMemoryPressureDurationSec' => 10,
              },
            }
          end

          it {
            is_expected.to contain_service('systemd-oomd').with_ensure('running')
            is_expected.to contain_service('systemd-oomd').with_enable(true)
            is_expected.to have_ini_setting_resource_count(3)
            expect(subject).to contain_ini_setting('SwapUsedLimit').with(
              path: '/etc/systemd/oomd.conf',
              section: 'OOM',
              notify: 'Service[systemd-oomd]',
              value: '10‰',
            )

            expect(subject).to contain_ini_setting('DefaultMemoryPressureLimit').with(
              path: '/etc/systemd/oomd.conf',
              section: 'OOM',
              notify: 'Service[systemd-oomd]',
              value: '10%',
            )

            expect(subject).to contain_ini_setting('DefaultMemoryPressureDurationSec').with(
              path: '/etc/systemd/oomd.conf',
              section: 'OOM',
              notify: 'Service[systemd-oomd]',
              value: 10,
            )
          }
        end

        context 'when oomd_use_etc_conf is false' do
          let(:params) do
            {
              manage_oomd: true,
              oomd_settings: {
                'SwapUsedLimit' => '10‰',
              },
              oomd_use_etc_conf: false,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.not_to contain_ini_setting('SwapUsedLimit')
          }
        end

        context 'when oomd_purge_dropin_dirs is true' do
          let(:pre_condition) do
            'systemd::oomd::dropin_file { "test.conf": content => "[OOM]\nSwapUsedLimit=10‰\n" }'
          end
          let(:params) do
            {
              manage_oomd: true,
              oomd_purge_dropin_dirs: true,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_file('/etc/systemd/oomd.conf.d').with_purge(true).with_recurse(true)
          }
        end

        context 'when enabling sleep with options' do
          let(:params) do
            {
              manage_sleep: true,
              sleep_settings: {
                'AllowSuspend' => 'yes',
                'AllowHibernation' => 'no',
                'AllowHybridSleep' => '',
                'SuspendState' => 'mem freeze',
                'HibernateDelaySec' => '2h',
                'HibernateOnACPower' => {
                  'ensure' => 'absent',
                },
              },
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_class('systemd::sleep')
            is_expected.to have_ini_setting_resource_count(6)
            expect(subject).to contain_ini_setting('AllowSuspend').with(
              path: '/etc/systemd/sleep.conf',
              section: 'Sleep',
              notify: 'Systemd::Daemon_reexec[sleep.conf]',
              value: 'yes',
            )

            expect(subject).to contain_ini_setting('AllowHibernation').with(
              path: '/etc/systemd/sleep.conf',
              section: 'Sleep',
              notify: 'Systemd::Daemon_reexec[sleep.conf]',
              value: 'no',
            )

            expect(subject).to contain_ini_setting('AllowHybridSleep').with(
              path: '/etc/systemd/sleep.conf',
              section: 'Sleep',
              notify: 'Systemd::Daemon_reexec[sleep.conf]',
              value: '',
            )

            expect(subject).to contain_ini_setting('SuspendState').with(
              path: '/etc/systemd/sleep.conf',
              section: 'Sleep',
              notify: 'Systemd::Daemon_reexec[sleep.conf]',
              value: 'mem freeze',
            )

            expect(subject).to contain_ini_setting('HibernateDelaySec').with(
              path: '/etc/systemd/sleep.conf',
              section: 'Sleep',
              notify: 'Systemd::Daemon_reexec[sleep.conf]',
              value: '2h',
            )

            expect(subject).to contain_ini_setting('HibernateOnACPower').with(
              path: '/etc/systemd/sleep.conf',
              section: 'Sleep',
              notify: 'Systemd::Daemon_reexec[sleep.conf]',
              ensure: 'absent',
            )
          }
        end

        context 'when sleep_use_etc_conf is false' do
          let(:params) do
            {
              manage_sleep: true,
              sleep_settings: {
                'AllowSuspend' => 'yes',
              },
              sleep_use_etc_conf: false,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.not_to contain_ini_setting('AllowSuspend')
          }
        end

        context 'when sleep_purge_dropin_dirs is true' do
          let(:pre_condition) do
            'systemd::sleep::dropin_file { "test.conf": content => "[Sleep]\nAllowSuspend=yes\n" }'
          end
          let(:params) do
            {
              manage_sleep: true,
              sleep_purge_dropin_dirs: true,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_file('/etc/systemd/sleep.conf.d').with_purge(true).with_recurse(true)
          }
        end

        context 'when enabling nspawn' do
          let(:params) do
            {
              manage_nspawn: true,
            }
          end

          case facts[:os]['family']
          when 'RedHat'
            case facts[:os]['release']['major']
            when '7'
              it { is_expected.not_to contain_package('systemd-container') } # rubocop:disable RSpec/RepeatedExample
            else
              it { is_expected.to contain_package('systemd-container').with_ensure('present') } # rubocop:disable RSpec/RepeatedExample
            end
          when 'Debian'
            it { is_expected.to contain_package('systemd-container').with_ensure('present') } # rubocop:disable RSpec/RepeatedExample
          else
            it { is_expected.not_to contain_package('systemd-container') } # rubocop:disable RSpec/RepeatedExample
          end
        end

        context 'when enabling timesyncd' do
          let(:params) do
            {
              manage_timesyncd: true,
            }
          end

          it {
            is_expected.to contain_service('systemd-timesyncd').with_ensure('running')
            is_expected.to contain_service('systemd-timesyncd').with_enable(true)
            is_expected.not_to contain_service('systemd-resolved').with_ensure('running')
            is_expected.not_to contain_service('systemd-resolved').with_enable(true)
            is_expected.not_to contain_service('systemd-networkd').with_ensure('running')
            is_expected.not_to contain_service('systemd-networkd').with_enable(true)
          }

          if facts[:os]['family'] == 'Debian'
            it { is_expected.to contain_package('systemd-timesyncd') }
          else
            it { is_expected.not_to contain_package('systemd-timesyncd') }
          end
        end

        context 'when enabling timesyncd with NTP values (string)' do
          let(:params) do
            {
              manage_timesyncd: true,
              ntp_server: '0.pool.ntp.org 1.pool.ntp.org',
              fallback_ntp_server: '2.pool.ntp.org 3.pool.ntp.org',
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_ini_setting('ntp_server')
            is_expected.to contain_ini_setting('fallback_ntp_server')
          }
        end

        context 'when enabling timesyncd with NTP values (array)' do
          let(:params) do
            {
              manage_timesyncd: true,
              ntp_server: ['0.pool.ntp.org', '1.pool.ntp.org'],
              fallback_ntp_server: ['2.pool.ntp.org', '3.pool.ntp.org'],
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_ini_setting('ntp_server')
            is_expected.to contain_ini_setting('fallback_ntp_server')
          }
        end

        context 'when timesyncd_use_etc_conf is false' do
          let(:params) do
            {
              manage_timesyncd: true,
              timesyncd_use_etc_conf: false,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.not_to contain_ini_setting('NTP')
          }
        end

        context 'when timesyncd_purge_dropin_dirs is true' do
          let(:pre_condition) do
            'systemd::timesyncd::dropin_file { "test.conf": content => "[Time]\nNTP=0.pool.ntp.org\n" }'
          end
          let(:params) do
            {
              manage_timesyncd: true,
              timesyncd_purge_dropin_dirs: true,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_file('/etc/systemd/timesyncd.conf.d').with_purge(true).with_recurse(true)
          }
        end

        context 'when setting timezone' do
          let(:params) do
            {
              timezone: 'America/Chicago',
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_exec('set system timezone').with_command('timedatectl set-timezone America/Chicago')
            is_expected.not_to contain_exec('set local hardware clock to local time')
            is_expected.not_to contain_exec('set local hardware clock to UTC time')
          }
        end

        context 'when setting rtc-local is true' do
          let(:params) do
            {
              set_local_rtc: true,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_exec('set local hardware clock to local time')
            is_expected.not_to contain_exec('set local hardware clock to UTC time')
          }
        end

        context 'when setting rtc-local is false' do
          let(:params) do
            {
              set_local_rtc: false,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.not_to contain_exec('set local hardware clock to local time')
            is_expected.to contain_exec('set local hardware clock to UTC time')
          }
        end

        context 'when passing networks' do
          let :params do
            {
              networks: { 'uplink.network' => { 'content' => 'foo' }, 'uplink.netdev' => { 'content' => 'bar' } },
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_systemd__network('uplink.network').with_content('foo')
            is_expected.to contain_systemd__network('uplink.netdev').with_content('bar')
            is_expected.to contain_file('/etc/systemd/network/uplink.network')
            is_expected.to contain_file('/etc/systemd/network/uplink.netdev')
            is_expected.to have_systemd__network_resource_count(2)
          }
        end

        context 'when passing timers' do
          let :params do
            {
              timers: { 'first.timer' => { 'timer_content' => 'foo' }, 'second.timer' => { 'timer_content' => 'bar' } },
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_systemd__timer('first.timer').with_timer_content('foo')
            is_expected.to contain_systemd__timer('second.timer').with_timer_content('bar')
            is_expected.to contain_systemd__unit_file('first.timer').with_content('foo')
            is_expected.to contain_systemd__unit_file('second.timer').with_content('bar')
            is_expected.to contain_file('/etc/systemd/system/first.timer')
            is_expected.to contain_file('/etc/systemd/system/second.timer')
            is_expected.to have_systemd__timer_resource_count(2)
            is_expected.to have_systemd__unit_file_resource_count(2)
          }
        end

        context 'when passing tmpfiles' do
          let :params do
            {
              tmpfiles: { 'first_tmpfile.conf' => { 'content' => 'foo' }, 'second_tmpfile.conf' => { 'content' => 'bar' } },
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_systemd__tmpfile('first_tmpfile.conf').with_content('foo')
            is_expected.to contain_systemd__tmpfile('second_tmpfile.conf').with_content('bar')
            is_expected.to contain_file('/etc/tmpfiles.d/first_tmpfile.conf')
            is_expected.to contain_file('/etc/tmpfiles.d/second_tmpfile.conf')
            is_expected.to have_systemd__tmpfile_resource_count(2)
          }
        end

        context 'when passing unit_files' do
          let :params do
            {
              unit_files: { 'first.service' => { 'content' => 'foo' }, 'second.service' => { 'content' => 'bar' } },
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_systemd__unit_file('first.service').with_content('foo')
            is_expected.to contain_systemd__unit_file('second.service').with_content('bar')
            is_expected.to contain_file('/etc/systemd/system/first.service')
            is_expected.to contain_file('/etc/systemd/system/second.service')
            is_expected.to have_systemd__unit_file_resource_count(2)
          }
        end

        context 'when managing Accounting options' do
          let :params do
            {
              manage_accounting: true,
            }
          end

          it { is_expected.to contain_class('systemd::service_manager') }

          case facts[:os]['family']
          when 'Archlinux', 'Gentoo'
            accounting = %w[DefaultCPUAccounting DefaultIOAccounting DefaultIPAccounting DefaultMemoryAccounting DefaultTasksAccounting]
          when 'Debian'
            accounting = %w[DefaultCPUAccounting DefaultMemoryAccounting]
          when 'RedHat', 'Suse'
            accounting = %w[DefaultCPUAccounting DefaultMemoryAccounting DefaultTasksAccounting]
          end
          accounting.each do |account|
            it { is_expected.to contain_ini_setting("system/#{account}") }
          end
          it { is_expected.to compile.with_all_deps }

          context 'when both manage_accounting and manage_system_conf are enabled' do
            let :params do
              super().merge(
                manage_system_conf: true,
                system_settings: {
                  'DefaultTimeoutStartSec' => '120s',
                  'DefaultCPUAccounting' => true,
                  'DefaultMemoryAccounting' => { 'ensure' => 'absent' },
                },
              )
            end

            it {
              is_expected.to compile.with_all_deps
              is_expected.to contain_ini_setting('system/DefaultTimeoutStartSec').with_ensure('present').with_value('120s')
              # Value is overridden by accounting settings
              is_expected.to contain_ini_setting('system/DefaultCPUAccounting').with_ensure('present').with_value('yes')
              # Ensure and value are overridden by accounting settings
              is_expected.to contain_ini_setting('system/DefaultMemoryAccounting').with_ensure('present').with_value('yes')
              # Included by accounting
              is_expected.to contain_ini_setting('system/DefaultIOAccounting').with_ensure('present').with_value('yes')
            }
          end
        end

        context 'when managing system service manager config' do
          let :params do
            {
              manage_system_conf: true,
              system_settings: {
                'DefaultTimeoutStartSec' => '120s',
                'DefaultCPUAccounting' => true,
                'DefaultMemoryAccounting' => { 'ensure' => 'absent' },
              },
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to have_ini_setting_resource_count(3)
            is_expected.to contain_ini_setting('system/DefaultMemoryAccounting').with_ensure('absent')
          }

          it do
            is_expected.to contain_ini_setting('system/DefaultTimeoutStartSec').with(
              ensure: 'present',
              path: '/etc/systemd/system.conf',
              value: '120s',
            )

            is_expected.to contain_ini_setting('system/DefaultCPUAccounting').with(
              ensure: 'present',
              path: '/etc/systemd/system.conf',
              value: true,
            )
          end

          it { is_expected.to contain_systemd__daemon_reexec('system.conf') }

          it {
            is_expected.to contain_ini_setting('system/DefaultTimeoutStartSec')
              .that_notifies('Systemd::Daemon_reexec[system.conf]')
          }
        end

        context 'when system_purge_dropin_dirs is true' do
          let(:pre_condition) do
            'systemd::system::dropin_file { "test.conf": content => "[Manager]\nDefaultTimeoutStartSec=60s\n" }'
          end
          let(:params) do
            {
              manage_system_conf: true,
              system_purge_dropin_dirs: true,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_file('/etc/systemd/system.conf.d').with_purge(true).with_recurse(true)
          }
        end

        context 'when managing user service manager config' do
          let :params do
            {
              manage_user_conf: true,
              user_settings: {
                'DefaultTimeoutStartSec' => '123s',
                'DefaultLimitCORE' => 'infinity',
                'DefaultLimitCPU' => { 'ensure' => 'absent' },
              },
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to have_ini_setting_resource_count(3)
            is_expected.to contain_ini_setting('user/DefaultLimitCPU').with_ensure('absent')
            is_expected.to contain_ini_setting('user/DefaultTimeoutStartSec').with(
              ensure: 'present',
              path: '/etc/systemd/user.conf',
              value: '123s',
            )

            is_expected.to contain_ini_setting('user/DefaultLimitCORE').with(
              ensure: 'present',
              path: '/etc/systemd/user.conf',
              value: 'infinity',
            )
          }

          it { is_expected.to contain_systemd__daemon_reexec('user.conf') }

          it {
            is_expected.to contain_ini_setting('user/DefaultTimeoutStartSec')
              .that_notifies('Systemd::Daemon_reexec[user.conf]')
          }
        end

        context 'when user_purge_dropin_dirs is true' do
          let(:pre_condition) do
            'systemd::user::dropin_file { "test.conf": content => "[Manager]\nDefaultTimeoutStartSec=60s\n" }'
          end
          let(:params) do
            {
              manage_user_conf: true,
              user_purge_dropin_dirs: true,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_file('/etc/systemd/user.conf.d').with_purge(true).with_recurse(true)
          }
        end

        context 'when enabling journald with options' do
          let(:params) do
            {
              manage_journald: true,
              journald_settings: {
                'Storage' => 'auto',
                'MaxRetentionSec' => '5day',
                'MaxLevelStore' => {
                  'ensure' => 'absent',
                },
              },
            }
          end

          it {
            is_expected.to compile.with_all_deps
            expect(subject).to contain_service('systemd-journald').with(
              ensure: 'running',
            )

            is_expected.to have_ini_setting_resource_count(3)

            expect(subject).to contain_ini_setting('Storage').with(
              path: '/etc/systemd/journald.conf',
              section: 'Journal',
              notify: 'Service[systemd-journald]',
              value: 'auto',
            )

            expect(subject).to contain_ini_setting('MaxRetentionSec').with(
              path: '/etc/systemd/journald.conf',
              section: 'Journal',
              notify: 'Service[systemd-journald]',
              value: '5day',
            )

            expect(subject).to contain_ini_setting('MaxLevelStore').with(
              path: '/etc/systemd/journald.conf',
              section: 'Journal',
              notify: 'Service[systemd-journald]',
              ensure: 'absent',
            )
          }
        end

        context 'when disabling journald' do
          let(:params) do
            {
              manage_journald: false,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.not_to contain_service('systemd-journald')
            is_expected.not_to contain_file('/etc/systemd/journald.conf')
          }
        end

        context 'when journald_use_etc_conf is false' do
          let(:params) do
            {
              journald_settings: {
                'Storage' => 'auto',
              },
              journald_use_etc_conf: false,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.not_to contain_ini_setting('Storage')
          }
        end

        context 'when journald_purge_dropin_dirs is true' do
          let(:pre_condition) do
            'systemd::journald::dropin_file { "test.conf": content => "[Journal]\nStorage=persistent\n" }'
          end
          let(:params) do
            {
              journald_purge_dropin_dirs: true,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_file('/etc/systemd/journald.conf.d').with_purge(true).with_recurse(true)
          }
        end

        context 'when journal-upload and journal-remote is enabled' do
          let(:params) do
            {
              manage_journal_upload: true,
              journal_upload_settings: {
                'URL' => 'https://central.server:19532',
                'ServerKeyFile' => '/tmp/key-upload.pem',
                'ServerCertificateFile' => {
                  'ensure' => 'absent',
                },
                'TrustedCertificateFile' => '/tmp/cert-upload.pem',
              },
              manage_journal_remote: true,
              journal_remote_settings: {
                'SplitMode' => 'host',
                'ServerKeyFile' => '/tmp/key-remote.pem',
                'ServerCertificateFile' => '/tmp/cert-remote.pem',
                'TrustedCertificateFile' => {
                  'ensure' => 'absent',
                },
              },
            }
          end

          it {
            is_expected.to compile.with_all_deps

            is_expected.to contain_service('systemd-journal-upload').with(
              ensure: 'running',
              enable: true,
            )

            is_expected.to contain_service('systemd-journal-remote').with(
              ensure: 'running',
            )

            is_expected.to have_ini_setting_resource_count(8)

            expect(subject).to contain_ini_setting('journal-upload_TrustedCertificateFile').with(
              path: '/etc/systemd/journal-upload.conf',
              section: 'Upload',
              setting: 'TrustedCertificateFile',
              notify: 'Service[systemd-journal-upload]',
              value: '/tmp/cert-upload.pem',
            )

            expect(subject).to contain_ini_setting('journal-remote_TrustedCertificateFile').with(
              path: '/etc/systemd/journal-remote.conf',
              section: 'Remote',
              setting: 'TrustedCertificateFile',
              notify: 'Service[systemd-journal-remote]',
              ensure: 'absent',
            )

            expect(subject).to contain_ini_setting('journal-upload_ServerCertificateFile').with(
              path: '/etc/systemd/journal-upload.conf',
              section: 'Upload',
              setting: 'ServerCertificateFile',
              notify: 'Service[systemd-journal-upload]',
              ensure: 'absent',
            )

            expect(subject).to contain_ini_setting('journal-remote_ServerCertificateFile').with(
              path: '/etc/systemd/journal-remote.conf',
              section: 'Remote',
              setting: 'ServerCertificateFile',
              notify: 'Service[systemd-journal-remote]',
              value: '/tmp/cert-remote.pem',
            )
          }
        end

        context 'when journal-upload/journal-remote is not enabled' do
          let(:params) do
            {
              manage_journal_upload: false,
              manage_journal_remote: false,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.not_to contain_service('systemd-journal-upload')
            is_expected.not_to contain_service('systemd-journal-remote')
          }
        end

        context 'when disabling udevd management' do
          let(:params) do
            {
              manage_udevd: false,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.not_to contain_service('systemd-udevd')
            is_expected.not_to contain_file('/etc/udev/udev.conf')
            is_expected.not_to contain_file('/etc/udev/rules.d')
          }
        end

        context 'with default udev parameters' do
          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_exec('systemd-udev_reload').with_refreshonly(true)
            is_expected.not_to contain_service('systemd-udevd')
          }
        end

        context 'when working with udevd and no custom rules' do
          let(:params) do
            {
              manage_udevd: true,
              udev_log: 'daemon',
              udev_children_max: 1,
              udev_exec_delay: 2,
              udev_event_timeout: 3,
              udev_resolve_names: 'early',
              udev_timeout_signal: 'SIGKILL',
            }
          end

          it {
            is_expected.to compile.with_all_deps

            expect(subject).to contain_service('systemd-udevd')
              .with(enable: true,
                    ensure: 'running')

            expect(subject).to contain_file('/etc/udev/udev.conf')
              .with(ensure: 'file',
                    owner: 'root',
                    group: 'root',
                    mode: '0444')
              .with_content(%r{^udev_log=daemon$})
              .with_content(%r{^children_max=1$})
              .with_content(%r{^exec_delay=2$})
              .with_content(%r{^event_timeout=3$})
              .with_content(%r{^resolve_names=early$})
              .with_content(%r{^timeout_signal=SIGKILL$})

            is_expected.to contain_file('/etc/udev/rules.d').with_ensure('directory').with_purge(false)
          }
        end

        context 'when working with udevd and a rule set' do
          let(:params) do
            {
              manage_udevd: true,
              udev_reload: true,
              udev_log: 'daemon',
              udev_children_max: 1,
              udev_exec_delay: 2,
              udev_event_timeout: 3,
              udev_resolve_names: 'early',
              udev_timeout_signal: 'SIGKILL',
              udev_rules: { 'example_raw.rules' => {
                'rules' => [
                  '# I am a comment',
                  'ACTION=="add", KERNEL=="sda", RUN+="/bin/raw /dev/raw/raw1 %N"',
                  'ACTION=="add", KERNEL=="sdb", RUN+="/bin/raw /dev/raw/raw2 %N"',
                ],
              } },

            }
          end

          context 'when enabling udevd management and rule purging' do
            let(:params) do
              {
                manage_udevd: true,
                udev_purge_rules: true,
                udev_reload: true,
              }
            end

            it {
              is_expected.to compile.with_all_deps
              is_expected.to contain_file('/etc/udev/rules.d').with_ensure('directory').with_purge(true)
            }
          end

          it {
            is_expected.to compile.with_all_deps

            expect(subject).to contain_service('systemd-udevd')
              .with(enable: true,
                    ensure: 'running')

            expect(subject).to contain_file('/etc/udev/udev.conf')
              .with(ensure: 'file',
                    owner: 'root',
                    group: 'root',
                    mode: '0444')
              .with_content(%r{^udev_log=daemon$})
              .with_content(%r{^children_max=1$})
              .with_content(%r{^exec_delay=2$})
              .with_content(%r{^event_timeout=3$})
              .with_content(%r{^resolve_names=early$})
              .with_content(%r{^timeout_signal=SIGKILL$})

            expect(subject).to contain_systemd__udev__rule('example_raw.rules')
              .with(rules: [
                      '# I am a comment',
                      'ACTION=="add", KERNEL=="sda", RUN+="/bin/raw /dev/raw/raw1 %N"',
                      'ACTION=="add", KERNEL=="sdb", RUN+="/bin/raw /dev/raw/raw2 %N"',
                    ])

            is_expected.to contain_exec('systemd-udev_reload')
            is_expected.to contain_file('/etc/udev/rules.d/example_raw.rules').that_notifies('Exec[systemd-udev_reload]')
          }
        end

        context 'with machine-info' do
          let(:params) do
            {
              machine_info_settings: {
                'PRETTY_HOSTNAME' => 'example hostname',
              },
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_shellvar('PRETTY_HOSTNAME').with(value: 'example hostname')
          }
        end

        context 'when enabling logind with options' do
          let(:params) do
            {
              manage_logind: true,
              logind_settings: {
                'HandleSuspendKey' => 'ignore',
                'KillUserProcesses' => 'no',
                'KillExcludeUsers' => %w[a b],
                'RemoveIPC' => {
                  'ensure' => 'absent',
                },
                'UserTasksMax' => '10000',
              },
              loginctl_users: {
                'foo' => { 'linger' => 'enabled' },
              },
            }
          end

          it {
            is_expected.to compile.with_all_deps

            expect(subject).to contain_service('systemd-logind').with(
              ensure: 'running',
            )

            is_expected.to have_ini_setting_resource_count(5)

            expect(subject).to contain_ini_setting('HandleSuspendKey').with(
              path: '/etc/systemd/logind.conf',
              section: 'Login',
              notify: 'Service[systemd-logind]',
              value: 'ignore',
            )

            expect(subject).to contain_ini_setting('KillUserProcesses').with(
              path: '/etc/systemd/logind.conf',
              section: 'Login',
              notify: 'Service[systemd-logind]',
              value: 'no',
            )

            expect(subject).to contain_ini_setting('KillExcludeUsers').with(
              path: '/etc/systemd/logind.conf',
              section: 'Login',
              notify: 'Service[systemd-logind]',
              value: 'a b',
            )

            expect(subject).to contain_ini_setting('RemoveIPC').with(
              path: '/etc/systemd/logind.conf',
              section: 'Login',
              notify: 'Service[systemd-logind]',
              ensure: 'absent',
            )

            expect(subject).to contain_ini_setting('UserTasksMax').with(
              path: '/etc/systemd/logind.conf',
              section: 'Login',
              notify: 'Service[systemd-logind]',
              value: '10000',
            )

            is_expected.to contain_loginctl_user('foo').with(linger: 'enabled')
          }
        end

        context 'when logind_use_etc_conf is false' do
          let(:params) do
            {
              manage_logind: true,
              logind_settings: {
                'HandleSuspendKey' => 'ignore',
              },
              logind_use_etc_conf: false,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.not_to contain_ini_setting('HandleSuspendKey')
          }
        end

        context 'when logind_purge_dropin_dirs is true' do
          let(:pre_condition) do
            'systemd::logind::dropin_file { "test.conf": content => "[Login]\nHandleSuspendKey=ignore\n" }'
          end
          let(:params) do
            {
              manage_logind: true,
              logind_purge_dropin_dirs: true,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_file('/etc/systemd/logind.conf.d').with_purge(true).with_recurse(true)
          }
        end

        context 'when passing dropin_files' do
          let(:params) do
            {
              dropin_files: {
                'my-foo.conf' => {
                  'unit' => 'foo.service',
                  'content' => '[Service]\nReadWritePaths=/',
                },
              },
            }
          end

          it { is_expected.to contain_systemd__dropin_file('my-foo.conf').with_content('[Service]\nReadWritePaths=/') }
        end

        context 'when passing manage_units' do
          let(:params) do
            {
              manage_units: {
                'special.service' => {
                  'ensure' => 'present',
                  'unit_entry' => { 'Description' => 'My Special Unit' },
                  'service_entry' => { 'TimeoutStartSec' => '100h' },
                },
              },
            }
          end

          it {
            is_expected.to contain_systemd__manage_unit('special.service')
              .with_ensure('present')
              .with_unit_entry({ 'Description' => 'My Special Unit' })
              .with_service_entry({ 'TimeoutStartSec' => '100h' })
          }
        end

        describe '`purge_units` parameter' do
          context 'by default' do
            it { is_expected.not_to contain_class('systemd::purge_units') }
          end

          context 'when `purge_units` is `true`' do
            let(:params) do
              {
                purge_units: true,
              }
            end

            it { is_expected.to contain_class('systemd::purge_units').with_paths(['/etc/systemd/system']) }
          end

          context 'when `purge_units` is an array of paths' do
            let(:params) do
              {
                purge_units: ['/path1', '/path2'],
              }
            end

            it { is_expected.to contain_class('systemd::purge_units').with_paths(['/path1', '/path2']) }
          end
        end

        context 'when passing manage_dropins' do
          let(:params) do
            {
              manage_dropins: {
                'foo.conf' => {
                  'unit' => 'special.slice',
                  'slice_entry' => { 'CPUQuota' => '999%' },
                },
                'bar.conf' => {
                  'unit' => 'special.timer',
                  'timer_entry' => { 'OnCalendar' => ['', 'Daily'] },
                },

              },
            }
          end

          it {
            is_expected.to contain_systemd__manage_dropin('foo.conf')
              .with_unit('special.slice')
              .with_slice_entry({ 'CPUQuota' => '999%' })

            is_expected.to contain_systemd__manage_dropin('bar.conf')
              .with_unit('special.timer')
              .with_timer_entry({ 'OnCalendar' => ['', 'Daily'] })
          }
        end

        context 'when passing user_services' do
          let(:params) do
            {
              user_services: {
                'podman-restart.service' => {
                  'ensure' => true,
                  'enable' => true,
                  'user' => 'podman',
                },
              },
            }
          end

          it {
            is_expected.to contain_systemd__user_service('podman-restart.service')
              .with_ensure(true)
              .with_enable(true)
              .with_user('podman')
          }
        end

        context 'when passing sysusers' do
          let(:facts) { super().merge(systemd_version: '251') }
          let(:params) do
            {
              sysusers: {
                'myuser.conf' => {
                  'content' => "u myuser - \"My User\" /var/lib/myuser\n",
                },
              },
            }
          end

          it { is_expected.to contain_systemd__sysuser('myuser.conf').with_content("u myuser - \"My User\" /var/lib/myuser\n") }
        end

        context 'when passing modules_loads' do
          let(:params) do
            {
              modules_loads: {
                'mymodule.conf' => {
                  'content' => "mymodule\n",
                },
              },
            }
          end

          it { is_expected.to contain_systemd__modules_load('mymodule.conf').with_content("mymodule\n") }
        end

        context 'when passing timer_wrappers' do
          let(:params) do
            {
              timer_wrappers: {
                'my-job' => {
                  'ensure' => 'present',
                  'command' => '/usr/bin/true',
                  'on_calendar' => 'daily',
                },
              },
            }
          end

          it {
            is_expected.to contain_systemd__timer_wrapper('my-job')
              .with_ensure('present')
              .with_command('/usr/bin/true')
              .with_on_calendar('daily')
          }
        end

        context 'with managed networkd directory' do
          let :params do
            {
              manage_networkd: true,
              manage_all_network_files: true,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_class('systemd::networkd')
            is_expected.to contain_file('/etc/systemd/network').with_ensure('directory')
          }
        end

        context 'when not managing systemd-coredump' do
          let :params do
            {
              manage_coredump: false,
              coredump_settings: { 'Storage' => 'none' },
            }
          end

          it { is_expected.not_to contain_class('systemd::coredump') }
        end

        context 'when managing systemd-coredump' do
          let :params do
            {
              manage_coredump: true,
              coredump_settings: {
                'Storage' => 'none',
                'ProcessSizeMax' => '5000E',
                'Compress' => 'yes',
              },
            }
          end

          it {
            is_expected.to contain_class('systemd::coredump')
            is_expected.to contain_systemd__dropin_file('coredump_backtrace.conf').with_ensure('absent')

            is_expected.to contain_ini_setting('coredump_Storage')

            is_expected.to contain_ini_setting('coredump_Storage').with(
              {
                path: '/etc/systemd/coredump.conf',
                section: 'Coredump',
                setting: 'Storage',
                value: 'none',
              },
            )

            is_expected.to contain_ini_setting('coredump_ProcessSizeMax').with(
              {
                path: '/etc/systemd/coredump.conf',
                section: 'Coredump',
                setting: 'ProcessSizeMax',
                value: '5000E',
              },
            )

            is_expected.to contain_ini_setting('coredump_Compress').with(
              {
                path: '/etc/systemd/coredump.conf',
                section: 'Coredump',
                setting: 'Compress',
                value: 'yes',
              },
            )
          }

          context 'with backtrace false' do
            let :params do
              super().merge({ coredump_backtrace: false })
            end

            it { is_expected.to contain_systemd__dropin_file('coredump_backtrace.conf').with_ensure('absent') }
          end

          context 'with coredump_sysctl_manage true and backtrace true' do
            let :params do
              super().merge({ coredump_backtrace: true })
            end

            it {
              is_expected.to contain_systemd__dropin_file('coredump_backtrace.conf').with_ensure('file')
              is_expected.to contain_systemd__dropin_file('coredump_backtrace.conf').with_content(%r{^ExecStart=.*--backtrace$})
            }
          end
        end

        context 'when coredump_use_etc_conf is false' do
          let(:params) do
            {
              manage_coredump: true,
              coredump_settings: {
                'Storage' => 'none',
              },
              coredump_use_etc_conf: false,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.not_to contain_ini_setting('coredump_Storage')
          }
        end

        context 'when coredump_purge_dropin_dirs is true' do
          let(:pre_condition) do
            'systemd::coredump::dropin_file { "test.conf": content => "[Coredump]\nStorage=none\n" }'
          end
          let(:params) do
            {
              manage_coredump: true,
              coredump_purge_dropin_dirs: true,
            }
          end

          it {
            is_expected.to compile.with_all_deps
            is_expected.to contain_file('/etc/systemd/coredump.conf.d').with_purge(true).with_recurse(true)
          }
        end

        context 'with install_runuser true' do
          let :params do
            { install_runuser: true }
          end

          it { is_expected.to contain_package('util-linux').with_ensure('installed') }
        end
      end
    end
  end
end
