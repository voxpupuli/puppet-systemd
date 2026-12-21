# This module allows triggering systemd commands once for all modules
#
# @api public
#
# @param default_target
#   The default systemd boot target, unmanaged if set to undef.
#
# @param networks
#   Hash of `systemd::network` resources
#
# @param timers
#   Hash of `systemd::timer` resources
#
# @param tmpfiles
#   Hash of `systemd::tmpfile` resources
#
# @param unit_files
#   Hash of `systemd::unit_file` resources
#
# @param user_services
#   Hash of `systemd::user_service` resources
#
# @param sysusers
#   Hash of `systemd::sysuser` resources
#
# @param modules_loads
#   Hash of `systemd::modules_load` resources
#
# @param timer_wrappers
#   Hash of `systemd::timer_wrapper` resources
#
# @param manage_resolved
#   Manage the systemd resolver
#
# @param resolved_ensure
#   The state that the ``resolved`` service should be in. When migrating from 'running' to
#   'stopped' an attempt will be made to restore a working `/etc/resolv.conf` using
#   `/run/systemd/resolve/resolv.conf`.
#
# @param resolved_package
#   The name of a systemd sub package needed for systemd-resolved if one needs to be installed.
#
# @param resolved_libraries
#   List of library packages needed for systemd-resolved.
#
# @param resolved_synthesize_hostname
#   Control if the hostname lookup via systemd should be synthesized.
#
# @param resolved_use_etc_conf
#   Whether to use the /etc/systemd/resolved.conf file.
#
# @param resolved_purge_dropin_dirs
#   Whether to purge the resolved dropin directories. This will remove any files in the dropin directories that are not managed by Puppet.
#
# @param manage_nspawn
#   Manage the systemd-nspawn@service and machinectl subsystem.
#
# @param nspawn_package
#   The name of a systemd sub package needed for the nspawn tools machinectl and
#   systemd-nspawn if one needs to be installed.
#
# @param dns
#   A space-separated list of IPv4 and IPv6 addresses to use as system DNS servers.
#   DNS requests are sent to one of the listed DNS servers in parallel to suitable
#   per-link DNS servers acquired from systemd-networkd.service(8) or set at runtime
#   by external applications. requires puppetlabs-inifile
#
# @param fallback_dns
#   A space-separated list of IPv4 and IPv6 addresses to use as the fallback DNS
#   servers. Any per-link DNS servers obtained from systemd-networkd take
#   precedence over this setting. requires puppetlabs-inifile
#
# @param domains
#   A space-separated list of domains host names or IP addresses to be used
#   systemd-resolved take precedence over this setting.
#
# @param llmnr
#   Takes a boolean argument or "resolve".
#
# @param multicast_dns
#   Takes a boolean argument or "resolve".
#
# @param dnssec
#   Takes a boolean argument or "allow-downgrade".
#
# @param dnsovertls
#   Takes a boolean argument or one of "yes", "opportunistic" or "no". "true" corresponds to
#   "opportunistic" and "false" (default) to "no".
#
# @param cache
#   Takes a boolean argument or "no-negative". If left `undef` the cache setting will not be modified.
#
# @param dns_stub_listener
#   Takes a boolean argument or one of "udp" and "tcp".
#   Setting it to `'absent'` will remove `DNSStubListener` existing entries from the configuration file
#
# @param dns_stub_listener_extra
#   Additional addresses for the DNS stub listener to listen on
#   Setting it to `'absent'` will remove `DNSStubListenerExtra` existing entries from the configuration file
#
# @param manage_resolv_conf
#   For when `manage_resolved` is `true` should the file `/etc/resolv.conf` be managed.
#
# @param use_stub_resolver
#   Takes a boolean argument. When "false" (default) it uses /run/systemd/resolve/resolv.conf
#   as /etc/resolv.conf. When "true", it uses /run/systemd/resolve/stub-resolv.conf
#   When `resolved_ensure` is `stopped` this parameter is ignored.
#
# @param manage_networkd
#   Manage the systemd network daemon
#
# @param networkd_ensure
#   The state that the ``networkd`` service should be in. **Warning** Since since v260 of systemd ensuring the service is stopped may only be transient, it is very likely some socket will activate the service nearly immediatly.
#
# @param networkd_package
#   Name of the package required for systemd-networkd, if any
#
# @param speed_meter
#   The value of the `/etc/systemd/networkd.conf` [Network] section `SpeedMeter` setting.
#
# @param speed_meter_interval
#   The value of the `/etc/systemd/networkd.conf` [Network] section `SpeedMeterIntervalSec` setting.
#
# @param manage_foreign_routing_policy_rules
#   The value of the `/etc/systemd/networkd.conf` [Network] section `ManageForeignRoutingPolicyRules` setting.
#
# @param manage_foreign_routes
#   The value of the `/etc/systemd/networkd.conf` [Network] section `ManageForeignRoutes` setting.
#
# @param manage_foreign_next_hops
#   The value of the `/etc/systemd/networkd.conf` [Network] section `ManageForeignNextHops` setting.
#
# @param route_table
#   The value of the `/etc/systemd/networkd.conf` [Network] section `ManageForeignNextHops` setting.
#
# @param ipv4_forwarding
#   The value of the `/etc/systemd/networkd.conf` [Network] section `IPv4Forwarding` setting.
#
# @param ipv6_forwarding
#   The value of the `/etc/systemd/networkd.conf` [Network] section `IPv6Forwarding` setting.
#
# @param ipv6_privacy_extensions
#   The value of the `/etc/systemd/networkd.conf` [Network] section `IPv6PrivacyExtensions` setting.
#
# @param use_domains
#   The value of the `/etc/systemd/networkd.conf` [Network] section `UseDomains` setting.
#
# @param ipv6_accept_ra_use_domains
#   The value of the `/etc/systemd/networkd.conf` [IPv6AcceptRA] section `UseDomains` setting.
#
# @param dhcpv4_client_identifier
#   The value of the `/etc/systemd/networkd.conf` [DHCPv4] section `ClientIdentifier` setting.
#
# @param dhcpv4_duid_type
#   The value of the `/etc/systemd/networkd.conf` [DHCPv4] section `DUIDType` setting.
#
# @param dhcpv4_duid_raw_data
#   The value of the `/etc/systemd/networkd.conf` [DHCPv4] section `DUIDRawData` setting.
#
# @param dhcpv4_use_domains
#   The value of the `/etc/systemd/networkd.conf` [DHCPv4] section `UseDomains` setting.
#
# @param dhcpv6_duid_type
#   The value of the `/etc/systemd/networkd.conf` [DHCPv6] section `DUIDType` setting.
#
# @param dhcpv6_duid_raw_data
#   The value of the `/etc/systemd/networkd.conf` [DHCPv6] section `DUIDRawData` setting.
#
# @param dhcpv6_use_domains
#   The value of the `/etc/systemd/networkd.conf` [DHCPv6] section `UseDomains` setting.
#
# @param dhcp_server_persist_leases
#   The value of the `/etc/systemd/networkd.conf` [DHCPServer] section `PersistLeases` setting.
#
# @param manage_timesyncd
#   Manage the systemd timesyncd daemon
#
# @param timesyncd_ensure
#   The state that the ``timesyncd`` service should be in
#
# @param timesyncd_package
#   Name of the package required for systemd-timesyncd, if any
#
# @param ntp_server
#   comma separated list of ntp servers, will be combined with interface specific
#   addresses from systemd-networkd. requires puppetlabs-inifile
#
# @param fallback_ntp_server
#   A space-separated list of NTP server host names or IP addresses to be used
#   as the fallback NTP servers. Any per-interface NTP servers obtained from
#   systemd-networkd take precedence over this setting. requires puppetlabs-inifile
#
# @param timezone
#   Set the system time zone to the specified value.
#   Available timezones can be listed with list-timezones.
#   If the RTC is configured to be in the local time, this will also update
#   the RTC time. This call will alter the /etc/localtime symlink.
#
# @param set_local_rtc
#   Takes a boolean argument. If "false", the system is configured to maintain
#   the RTC in universal time.
#   If "true", it will maintain the RTC in local time instead.
#   Note that maintaining the RTC in the local timezone is not fully supported
#   and will create various problems with time zone changes and daylight saving
#   adjustments. If at all possible, keep the RTC in UTC mode.
#
# @param timesyncd_use_etc_conf
#   Whether to use the /etc/systemd/timesyncd.conf file.
#
# @param timesyncd_purge_dropin_dirs
#   Whether to purge the timesyncd dropin directories. This will remove any files in the dropin directories that are not managed by Puppet.
#
# @param manage_journald
#   Manage the systemd journald
#
# @param journald_settings
#   Config Hash that is used to configure settings in journald.conf
#
# @param journald_use_etc_conf
#  Whether to use the /etc/systemd/journald.conf file.
#
# @param journald_purge_dropin_dirs
#  Whether to purge the journald dropin directories. This will remove any files in the dropin directories that are not managed by Puppet.
#
# @param manage_journal_upload
#   Manage the systemd journal upload to a remote server
#
# @param journal_upload_settings
#   Config Hash that is used to configure settings in journal-upload.conf
#
# @param manage_journal_remote
#   Manage the systemd journal remote server used to upload journals
#
# @param journal_remote_settings
#   Config Hash that is used to configure settings in journal-remote.conf
#
# @param manage_udevd
#   Manage the systemd udev daemon
#
# @param udev_log
#   The value of /etc/udev/udev.conf udev_log
#
# @param udev_children_max
#   The value of /etc/udev/udev.conf children_max
#
# @param udev_exec_delay
#   The value of /etc/udev/udev.conf exec_delay
#
# @param udev_event_timeout
#   The value of /etc/udev/udev.conf event_timeout
#
# @param udev_resolve_names
#   The value of /etc/udev/udev.conf resolve_names
#
# @param udev_timeout_signal
#   The value of /etc/udev/udev.conf timeout_signal
#
# @param udev_rules
#   Config Hash that is used to generate instances of our
#   `udev::rule` define.
#
# @param udev_reload
#   Whether udev rules should be automatically reloaded upon change.
#
# @param machine_info_settings
#   Settings to place into /etc/machine-info (hostnamectl)
#
# @param manage_logind
#   Manage the systemd logind
#
# @param logind_settings
#   Config Hash that is used to configure settings in logind.conf
#
# @param logind_use_etc_conf
#   Whether to use the /etc/systemd/logind.conf file.
#
# @param logind_purge_dropin_dirs
#   Whether to purge the logind dropin directories. This will remove any files in the dropin directories that are not managed by Puppet.
#
# @param loginctl_users
#   Config Hash that is used to generate instances of our type
#   `loginctl_user`.
#
# @param dropin_files
#   Configure dropin files via hiera and `systemd::dropin_file` with factory pattern
#
# @param manage_units
#   Configure units via hiera and `systemd::manage_unit` with factory pattern
#
# @param purge_units
#   When set to `true` will include `systemd::purge_units` with default options including the default systemd::manage_units path.
#   This will purge any previously managed systemd units created with `systemd::manage_unit`, (or the `manage_units` parameter from this base class.)
#   Can also be set to an array of paths if you have `systemd::manage_unit` resources using either the non-default path, or more than one path.
#   For finer control (such as restricting which unit types are purged) declare `systemd::purge_units` or `systemd_purge_units` directly.
#
# @param manage_dropins
#   Configure dropin files via hiera and `systemd::manage_dropin` with factory pattern
#
# @param manage_all_network_files
#
# @param network_path
#   where all networkd files are placed in
#
# @param manage_accounting
#   When enabled, the different accounting options (network traffic, IO,
#   CPU util...) are enabled for units.
#
# @param accounting
#   Hash of the different accounting options. This highly depends on the used
#   systemd version. The module provides sane defaults per operating system
#   using Hiera.
#
# @param purge_dropin_dirs
#   When enabled, unused directories for dropin files will be purged
#
# @param manage_coredump
#   Should systemd-coredump configuration be managed
#
# @param coredump_settings
#   Hash of systemd-coredump configurations for coredump.conf
#
# @param coredump_backtrace
#   Add --backtrace to systemd-coredump call systemd-coredump@.service unit
#
# @param coredump_use_etc_conf
#   Whether to use the /etc/systemd/coredump.conf file.
#
# @param coredump_purge_dropin_dirs
#   Whether to purge the coredump dropin directories. This will remove any files in the dropin directories that are not managed by Puppet.
#
# @param manage_oomd
#   Should systemd-oomd configuration be managed
#
# @param oomd_package
#   Name of the package required for systemd-oomd, if any
#
# @param oomd_ensure
#   The state that the ``oomd`` service should be in
#
# @param oomd_settings
#   Hash of systemd-oomd configurations for oomd.conf
#
# @param oomd_use_etc_conf
#   Whether to use the /etc/systemd/oomd.conf file.
#
# @param oomd_purge_dropin_dirs
#   Whether to purge the oomd dropin directories. This will remove any files in the dropin directories that are not managed by Puppet.
#
# @param manage_sleep
#   Should systemd sleep configuration be managed
#
# @param sleep_settings
#   Config Hash that is used to configure settings in sleep.conf
#
# @param sleep_use_etc_conf
#   Whether to use the /etc/systemd/sleep.conf file.
#
# @param sleep_purge_dropin_dirs
#   Whether to purge the sleep dropin directories. This will remove any files in the dropin directories that are not managed by Puppet.
#
# @param udev_purge_rules
#   Toggle if unmanaged files in /etc/udev/rules.d should be purged if manage_udevd is enabled
#
# @param manage_system_conf
#   Should system service manager configurations be managed
#
# @param system_settings
#   Config Hash that is used to configure settings in system.conf
#   NOTE: It's currently impossible to have multiple entries of the same key in
#   the settings.
#
# @param system_purge_dropin_dirs
#   Whether to purge the system.conf dropin directories. This will remove any files in the dropin directories that are not managed by Puppet.
#
# @param manage_user_conf
#   Should user service manager configurations be managed
#
# @param user_settings
#   Config Hash that is used to configure settings in user.conf
#   NOTE: It's currently impossible to have multiple entries of the same key in
#   the settings.
#
# @param user_purge_dropin_dirs
#   Whether to purge the user.conf dropin directories. This will remove any files in the dropin directories that are not managed by Puppet.
#
# @param install_runuser
#   If true, the util-linux package is installed, for runuser command.
#
class systemd (
  Optional[Pattern['^.+\.target$']]                   $default_target = undef,
  Hash[String,String]                                 $accounting = {},
  Stdlib::CreateResources                             $networks = {},
  Stdlib::CreateResources                             $timers = {},
  Stdlib::CreateResources                             $tmpfiles = {},
  Stdlib::CreateResources                             $unit_files = {},
  Stdlib::CreateResources                             $user_services = {},
  Stdlib::CreateResources                             $sysusers = {},
  Stdlib::CreateResources                             $modules_loads = {},
  Stdlib::CreateResources                             $timer_wrappers = {},
  Boolean                                             $manage_resolved = false,
  Optional[Enum['systemd-resolved']]                  $resolved_package = undef,
  Array[String[1]]                                    $resolved_libraries = [],
  Enum['stopped','running']                           $resolved_ensure = 'running',
  Optional[Boolean]                                   $resolved_synthesize_hostname = undef,
  Boolean                                             $resolved_use_etc_conf = true,
  Boolean                                             $resolved_purge_dropin_dirs = false,
  Optional[Variant[Array[String],String]]             $dns = undef,
  Optional[Variant[Array[String],String]]             $fallback_dns = undef,
  Optional[Variant[Array[String],String]]             $domains = undef,
  Optional[Variant[Boolean,Enum['resolve']]]          $llmnr = undef,
  Optional[Variant[Boolean,Enum['resolve']]]          $multicast_dns = undef,
  Optional[Variant[Boolean,Enum['allow-downgrade']]]  $dnssec = undef,
  Variant[Boolean,Enum['yes', 'opportunistic', 'no']] $dnsovertls = false,
  Optional[Variant[Boolean,Enum['no-negative']]]      $cache = undef,
  Optional[Variant[Boolean,Enum['udp','tcp','absent']]]  $dns_stub_listener = undef,
  Optional[Variant[Array[String[1]],Enum['absent']]] $dns_stub_listener_extra = undef,
  Boolean                                             $manage_resolv_conf = true,
  Boolean                                             $use_stub_resolver = false,
  Boolean                                             $manage_networkd = false,
  Enum['stopped','running']                           $networkd_ensure = 'running',
  Optional[String[1]]                                 $networkd_package = undef,
  Optional[Boolean]                                   $speed_meter = undef,
  Optional[Systemd::Timespan]                         $speed_meter_interval = undef,
  Optional[Boolean]                                   $manage_foreign_routing_policy_rules = undef,
  Optional[Boolean]                                   $manage_foreign_routes = undef,
  Optional[Boolean]                                   $manage_foreign_next_hops = undef,
  Optional[String[1]]                                 $route_table = undef,
  Optional[Boolean]                                   $ipv4_forwarding = undef,
  Optional[Boolean]                                   $ipv6_forwarding = undef,
  Optional[Variant[Boolean,Enum['prefer-public','kernel']]] $ipv6_privacy_extensions = undef,
  Optional[Variant[Boolean,Enum['route']]]            $use_domains = undef,
  Optional[Variant[Boolean,Enum['route']]]            $ipv6_accept_ra_use_domains = undef,
  Optional[Enum['mac','duid']]                        $dhcpv4_client_identifier = undef,
  Optional[Variant[Integer[0,65535],String[1]]]       $dhcpv4_duid_type = undef,
  Optional[String[1]]                                 $dhcpv4_duid_raw_data = undef,
  Optional[Variant[Boolean,Enum['route']]]            $dhcpv4_use_domains = undef,
  Optional[Variant[Integer[0,65535],String[1]]]       $dhcpv6_duid_type = undef,
  Optional[String[1]]                                 $dhcpv6_duid_raw_data = undef,
  Optional[Variant[Boolean,Enum['route']]]            $dhcpv6_use_domains = undef,
  Optional[Variant[Boolean,Enum['runtime']]]          $dhcp_server_persist_leases = undef,
  Boolean                                             $manage_timesyncd = false,
  Enum['stopped','running']                           $timesyncd_ensure = 'running',
  Optional[String[1]]                                 $timesyncd_package = undef,
  Optional[Variant[Array,String]]                     $ntp_server = undef,
  Optional[Variant[Array,String]]                     $fallback_ntp_server = undef,
  Optional[Boolean]                                   $set_local_rtc = undef,
  Optional[String[1]]                                 $timezone = undef,
  Boolean                                             $timesyncd_use_etc_conf = true,
  Boolean                                             $timesyncd_purge_dropin_dirs = false,
  Boolean                                             $manage_accounting = false,
  Boolean                                             $purge_dropin_dirs = true,
  Boolean                                             $manage_journald = true,
  Systemd::JournaldSettings                           $journald_settings = {},
  Boolean                                             $journald_use_etc_conf = true,
  Boolean                                             $journald_purge_dropin_dirs = false,
  Boolean                                             $manage_journal_upload = false,
  Systemd::JournalUploadSettings                      $journal_upload_settings = {},
  Boolean                                             $manage_journal_remote = false,
  Systemd::JournalRemoteSettings                      $journal_remote_settings = {},
  Systemd::MachineInfoSettings                        $machine_info_settings = {},
  Boolean                                             $manage_udevd = false,
  Optional[Variant[Integer,String]]                   $udev_log = undef,
  Optional[Integer]                                   $udev_children_max = undef,
  Optional[Integer]                                   $udev_exec_delay = undef,
  Optional[Integer]                                   $udev_event_timeout = undef,
  Optional[Enum['early', 'late', 'never']]            $udev_resolve_names = undef,
  Optional[Variant[Integer,String]]                   $udev_timeout_signal = undef,
  Boolean                                             $udev_reload = false,
  Boolean                                             $manage_logind = false,
  Systemd::LogindSettings                             $logind_settings = {},
  Boolean                                             $logind_use_etc_conf = true,
  Boolean                                             $logind_purge_dropin_dirs = false,
  Boolean                                             $manage_all_network_files = false,
  Stdlib::Absolutepath                                $network_path = '/etc/systemd/network',
  Stdlib::CreateResources                             $loginctl_users = {},
  Stdlib::CreateResources                             $dropin_files = {},
  Stdlib::CreateResources                             $manage_units = {},
  Variant[Boolean, Array[Stdlib::Absolutepath, 1]]    $purge_units = false,
  Stdlib::CreateResources                             $manage_dropins = {},
  Stdlib::CreateResources                             $udev_rules = {},
  Boolean                                             $manage_coredump = false,
  Boolean                                             $manage_nspawn = false,
  Optional[Enum['systemd-container']]                 $nspawn_package = undef,
  Systemd::CoredumpSettings                           $coredump_settings = {},
  Boolean                                             $coredump_backtrace = false,
  Boolean                                             $coredump_use_etc_conf = true,
  Boolean                                             $coredump_purge_dropin_dirs = false,
  Boolean                                             $manage_oomd = false,
  Optional[String[1]]                                 $oomd_package = undef,
  Enum['stopped','running']                           $oomd_ensure = 'running',
  Systemd::OomdSettings                               $oomd_settings = {},
  Boolean                                             $oomd_use_etc_conf = true,
  Boolean                                             $oomd_purge_dropin_dirs = false,
  Boolean                                             $manage_sleep = false,
  Systemd::SleepSettings                              $sleep_settings = {},
  Boolean                                             $sleep_use_etc_conf = true,
  Boolean                                             $sleep_purge_dropin_dirs = false,
  Boolean                                             $udev_purge_rules = false,
  Boolean                                             $manage_system_conf = false,
  Systemd::ServiceManagerSettings                     $system_settings = {},
  Boolean                                             $system_purge_dropin_dirs = false,
  Boolean                                             $manage_user_conf = false,
  Systemd::ServiceManagerSettings                     $user_settings = {},
  Boolean                                             $user_purge_dropin_dirs = false,
  Boolean                                             $install_runuser = false,
) {
  contain systemd::install

  if $default_target {
    $target = stdlib::shell_escape($default_target)
    exec { "systemctl set-default ${target}":
      command => "systemctl set-default ${target}",
      unless  => "test $(systemctl get-default) = ${target}",
      path    => $facts['path'],
    }
  }

  $networks.each |$network, $network_data| {
    systemd::network { $network:
      * => $network_data,
    }
  }
  $timers.each |$timer, $timer_data| {
    systemd::timer { $timer:
      * => $timer_data,
    }
  }
  $tmpfiles.each |$tmpfile, $tmpfile_data| {
    systemd::tmpfile { $tmpfile:
      * => $tmpfile_data,
    }
  }
  $unit_files.each |$unit_file, $unit_file_data| {
    systemd::unit_file { $unit_file:
      * => $unit_file_data,
    }
  }
  $user_services.each |$user_service, $user_service_data| {
    systemd::user_service { $user_service:
      * => $user_service_data,
    }
  }
  $sysusers.each |$sysuser, $sysuser_data| {
    systemd::sysuser { $sysuser:
      * => $sysuser_data,
    }
  }
  $modules_loads.each |$modules_load, $modules_load_data| {
    systemd::modules_load { $modules_load:
      * => $modules_load_data,
    }
  }
  $timer_wrappers.each |$timer_wrapper, $timer_wrapper_data| {
    systemd::timer_wrapper { $timer_wrapper:
      * => $timer_wrapper_data,
    }
  }

  if $manage_resolved and $facts['systemd_internal_services'] and $facts['systemd_internal_services']['systemd-resolved.service'] {
    contain systemd::resolved
    Class['systemd::install'] -> Class['systemd::resolved']
  }

  if $manage_networkd {
    contain systemd::networkd
    Class['systemd::install'] -> Class['systemd::networkd']
  }

  contain systemd::timedatectl

  if $manage_timesyncd and $facts['systemd_internal_services'] and $facts['systemd_internal_services']['systemd-timesyncd.service'] {
    contain systemd::timesyncd
  }

  if $manage_udevd {
    contain systemd::udevd
  }

  exec { 'systemd-udev_reload':
    command     => 'udevadm control --reload-rules && udevadm trigger',
    refreshonly => true,
    path        => $facts['path'],
  }

  # $manage_accounting is retained for backward compatibility
  if $manage_accounting or $manage_system_conf or $manage_user_conf {
    contain systemd::service_manager
  }

  unless empty($machine_info_settings) {
    contain systemd::machine_info
  }

  if $manage_journald {
    contain systemd::journald
  }

  if $manage_journal_upload {
    contain systemd::journal_upload
  }

  if $manage_journal_remote {
    contain systemd::journal_remote
  }

  if $manage_logind {
    contain systemd::logind
  }

  if $manage_coredump {
    contain systemd::coredump
  }

  if $manage_oomd {
    contain systemd::oomd
  }

  if $manage_sleep {
    contain systemd::sleep
    ensure_resource('systemd::daemon_reexec', 'sleep.conf')
  }

  $dropin_files.each |$name, $resource| {
    systemd::dropin_file { $name:
      * => $resource,
    }
  }

  $manage_units.each |$name, $resource| {
    systemd::manage_unit { $name:
      * => $resource,
    }
  }

  if $purge_units {
    if $purge_units =~ Array {
      class { 'systemd::purge_units': paths => $purge_units }
    } else {
      include systemd::purge_units
    }
  }

  $manage_dropins.each |$name, $resource| {
    systemd::manage_dropin { $name:
      * => $resource,
    }
  }

  # Ordering barrier so daemon-reexec runs before daemon-reload.
  # lint:ignore:anchor_resource
  anchor { 'systemd::reexec_before_reload': }
  # lint:endignore
}
