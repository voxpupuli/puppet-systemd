# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'systemd with manage_networkd true' do
  has_package = fact('os.family') == 'RedHat'
  package_name = if fact('os.name') == 'OracleLinux' && fact('os.release.major').to_i == 10
                   'oracle-epel-release-el10'
                 else
                   'epel-release'
                 end

  # On Enterprise Linux 8 and newer the package is shipped in EPEL
  before { install_package(default, package_name) if has_package && %w[OracleLinux CentOS AlmaLinux Rocky].include?(fact('os.name')) }

  context 'configure systemd-networkd' do
    let(:manifest) do
      <<~PUPPET
        class { 'systemd':
          manage_networkd => true,
        }
      PUPPET
    end

    it 'works idempotently with no errors' do
      apply_manifest(manifest, catch_failures: true)
      # Package systemd-networkd needs to be installed before fact $facts['internal_services'] is set
      apply_manifest(manifest, catch_failures: true) if has_package
      apply_manifest(manifest, catch_changes: true)
    end

    describe service('systemd-networkd') do
      it { is_expected.to be_running }
      it { is_expected.to be_enabled }
    end

    describe package('systemd-networkd'), if: has_package do
      it { is_expected.to be_installed }
    end
  end

  context 'configure systemd-networkd stopped' do
    let(:manifest) do
      <<~PUPPET
        # Stop networkd triggering sockets first so can
        # reach a stable state.
        if Integer($facts['systemd_version']) >= 260 {
          service{ [
            'systemd-networkd-varlink.socket',
            'systemd-networkd-varlink-metrics.socket',
            'systemd-networkd-resolve-hook.socket' ]:
            ensure => 'stopped',
          }
        }

        class { 'systemd':
          manage_networkd => true,
          networkd_ensure => 'stopped',
        }
      PUPPET
    end

    it 'works idempotently with no errors' do
      apply_manifest(manifest, catch_failures: true)
      apply_manifest(manifest, catch_changes: true)
    end

    describe service('systemd-networkd') do
      it { is_expected.not_to be_running }
      it { is_expected.not_to be_enabled }
    end
  end
end
