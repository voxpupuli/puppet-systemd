# @summary Creates a drop-in file for a systemd unit
#
# @api public
#
# @see systemd.unit(5)
#
# @param unit
#   The unit to create the drop-in for
#
# @param filename
#   The filename of the drop-in. The full path is determined using the path, unit and this filename.
#   Defaults to the resource title.
#
# @param ensure
#   The state of the drop-in file to ensure
#
# @param path
#   The main systemd configuration path
#
# @param selinux_ignore_defaults
#   If Puppet should ignore the default SELinux labels
#
# @param content
#   The full content of the drop-in file
#
#   * Mutually exclusive with `$source`
#
# @param source
#   The `File` resource compatible `source`
#
#   * Mutually exclusive with `$content`
#
# @param target
#   If set, will force the file to be a symlink to the given target
#
#   * Mutually exclusive with both `$source` and `$content`
#
# @param owner
#   The owner to set on the drop-in file
#
# @param group
#   The group to set on the drop-in file
#
# @param mode
#   The mode to set on the drop-in file
#
# @param show_diff
#   Whether to show the diff when updating drop-in file
#
# @param notify_service
#   Notify a service for the unit, if it exists
#
# @param daemon_reload
#   Call `systemd::daemon_reload` (`systemd::daemon_reexec` for `system.conf`/`user.conf`) to ensure that the modified drop-in file is loaded
#
# @example manage drop-in file for a service
#   systemd::dropin_file { 'override.conf':
#     unit    => 'foo.service',
#     content => file("${module_name}/foo-override.conf"),
#   }
#
# @example remove the same drop-in file from two paths
#   systemd::dropin_file { 'override.conf':
#     ensure => absent,
#     unit   => 'foo.service',
#   }
#   systemd::dropin_file { 'override.conf in /usr':
#     ensure   => absent,
#     unit     => 'foo.service',
#     filename => 'override.conf',
#     path     => '/usr/lib/systemd/system',
#   }
#
define systemd::dropin_file (
  Systemd::Dropin_unit                        $unit,
  Systemd::Dropin                             $filename                = $name,
  Enum['present', 'absent', 'file']           $ensure                  = 'present',
  Stdlib::Absolutepath                        $path                    = '/etc/systemd/system',
  Boolean                                     $selinux_ignore_defaults = false,
  Optional[Variant[String,Sensitive[String]]] $content                 = undef,
  Optional[String]                            $source                  = undef,
  Optional[Stdlib::Absolutepath]              $target                  = undef,
  String                                      $owner                   = 'root',
  String                                      $group                   = 'root',
  String                                      $mode                    = '0444',
  Boolean                                     $show_diff               = true,
  Boolean                                     $notify_service          = true,
  Boolean                                     $daemon_reload           = true,
) {
  include systemd

  if $target {
    $_ensure = 'link'
  } else {
    $_ensure = $ensure ? {
      'present' => 'file',
      default   => $ensure,
    }
  }

  $full_filename = "${path}/${unit}.d/${filename}"

  if $ensure != 'absent' {
    ensure_resource('file', dirname($full_filename),
      {
        ensure                  => directory,
        owner                   => 'root',
        group                   => 'root',
        mode                    => '0755',
        recurse                 => $systemd::purge_dropin_dirs,
        purge                   => $systemd::purge_dropin_dirs,
        selinux_ignore_defaults => $selinux_ignore_defaults,
      },
    )
  }

  file { $full_filename:
    ensure                  => $_ensure,
    content                 => $content,
    source                  => $source,
    target                  => $target,
    owner                   => $owner,
    group                   => $group,
    mode                    => $mode,
    selinux_ignore_defaults => $selinux_ignore_defaults,
    show_diff               => $show_diff,
  }

  # system.conf/user.conf need daemon-reexec to take effect.
  $_manager_conf = $unit =~ /^(system|user)\.conf$/

  if $daemon_reload {
    if $_manager_conf {
      ensure_resource('systemd::daemon_reexec', $unit)

      File[$full_filename] ~> Systemd::Daemon_reexec[$unit]
    } else {
      ensure_resource('systemd::daemon_reload', $unit)

      File[$full_filename] ~> Systemd::Daemon_reload[$unit]
    }
  }

  if $notify_service and !$_manager_conf {
    File[$full_filename] ~> Service <| title == $unit or name == $unit |>

    if $daemon_reload {
      Systemd::Daemon_reload[$unit] -> Service <| title == $unit or name == $unit |>
    }

    if $unit =~ /\.service$/ {
      $short_service_name = regsubst($unit, /\.service$/, '')
      File[$full_filename] ~> Service <| title == $short_service_name or name == $short_service_name |>

      if $daemon_reload {
        Systemd::Daemon_reload[$unit] -> Service <| title == $short_service_name or name == $short_service_name |>
      }
    }
  }
}
