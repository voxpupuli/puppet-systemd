# frozen_string_literal: true

require 'spec_helper'

describe 'systemd::networkd' do
  on_supported_os.each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }
      let(:pre_condition) do
        [
          'include systemd',
          # Fake assert_private function from stdlib to not fail within this test
          'function assert_private () { }',
        ]
      end

      # The data used for this test should match the hiera data example in the class documentation / readme
      let(:hiera_config) { 'spec/hiera.yaml' }

      # This should match the example in the class documentation / readme
      let(:interface_file) do
        <<~EOT
          #
          # This file is managed with puppet
          #
          # File name: 50-static.network
          #

          [Network]
          Gateway=192.168.0.1
          Address=192.168.0.15/24

          [Match]
          Name=enp2s0
        EOT
      end

      it { is_expected.to compile.with_all_deps }

      context 'when the foreign management flags are set to false' do
        let(:pre_condition) do
          [
            "class { 'systemd': manage_networkd => true, manage_foreign_routing_policy_rules => false, manage_foreign_routes => false, manage_foreign_next_hops => false }",
            'function assert_private () { }',
          ]
        end

        it { is_expected.to contain_ini_setting('manage_foreign_routing_policy_rules').with_value(false) }
        it { is_expected.to contain_ini_setting('manage_foreign_routes').with_value(false) }
        it { is_expected.to contain_ini_setting('manage_foreign_next_hops').with_value(false) }
      end

      it {
        is_expected.to contain_file('/etc/systemd/network/50-static.network')
          .with_content(interface_file)
      }

      it {
        is_expected.to contain_file('/etc/systemd/network/50-vrf.network')
      }

      it {
        is_expected.to contain_file('/etc/systemd/network/50-vrf.netdev')
      }

      it {
        is_expected.to contain_file('/etc/systemd/network/50-vrf.link')
      }
    end
  end
end
