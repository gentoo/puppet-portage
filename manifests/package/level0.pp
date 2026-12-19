# @summary
#   Configures and install portage backed packages, level 0
#
define portage::package::level0 (
  Stdlib::Ensure::Package $ensure = 'present',
  Optional[String] $target = undef,

  Optional[Array[Pattern[/\A\S+\z/]]] $use = undef,
  Optional[String] $use_version = undef,
  Optional[String] $use_slot = undef,
  Optional[String] $use_target = undef,

  Optional[Array[Pattern[/\A\S+\z/]]] $accept_keywords = undef,
  Optional[String] $accept_keywords_version = undef,
  Optional[String] $accept_keywords_slot = undef,
  Optional[String] $accept_keywords_target = undef,

  Optional[String] $mask_version = undef,
  Optional[String] $mask_slot = undef,
  Optional[String] $mask_target = undef,

  Optional[String] $unmask_version = undef,
  Optional[String] $unmask_slot = undef,
  Optional[String] $unmask_target = undef,
) {
  include portage

  $atom = $ensure ? {
    /(present|absent|purged|held|installed|latest)/ => $name,
    /./ => "=${name}-${ensure}",
    default => $name,
  }

  $removing = $ensure ? {
    /(absent|purged)/ => true,
    default => false,
  }

  $assigned_use_target = pick($use_target, $target)
  $assigned_accept_keywords_target = pick($accept_keywords_target, $target)
  $assigned_mask_target = pick($mask_target, $target)
  $assigned_unmask_target = pick($unmask_target, $target)

  if($use and !$removing) {
    package_use { $name:
      use     => $use,
      version => $use_version,
      slot    => $use_slot,
      target  => $assigned_use_target,
      notify  => [Exec["rebuild_${atom}"], Package[$name]],
    }
  }
  else {
    package_use { $name:
      ensure => absent,
      target => $assigned_use_target,
      notify => [Exec["rebuild_${atom}"], Package[$name]],
    }
  }

  if(!$removing and ($accept_keywords or $accept_keywords_version)) {
    if $accept_keywords == 'all' {
      $assigned_accept_keywords = undef
    }
    else {
      $assigned_accept_keywords = $accept_keywords
    }
    package_accept_keywords { $name:
      accept_keywords => $assigned_accept_keywords,
      version         => $accept_keywords_version,
      slot            => $accept_keywords_slot,
      target          => $assigned_accept_keywords_target,
      notify          => [Exec["rebuild_${atom}"], Package[$name]],
    }
  }
  else {
    package_accept_keywords { $name:
      ensure => absent,
      target => $assigned_accept_keywords_target,
      notify => [Exec["rebuild_${atom}"], Package[$name]],
    }
  }

  if(!$removing and ($mask_version or $mask_slot)) {
    if $mask_version == 'all' {
      $assigned_mask_version = undef
    }
    else {
      $assigned_mask_version = $mask_version
    }
    package_mask { $name:
      version => $assigned_mask_version,
      slot    => $mask_slot,
      target  => $assigned_mask_target,
      notify  => [Exec["rebuild_${atom}"], Package[$name]],
    }
  }
  else {
    package_mask { $name:
      ensure => absent,
      target => $assigned_mask_target,
      notify => [Exec["rebuild_${atom}"], Package[$name]],
    }
  }

  if(!$removing and ($unmask_version or $unmask_slot)) {
    if $unmask_version == 'all' {
      $assigned_unmask_version = undef
    }
    else {
      $assigned_unmask_version = $unmask_version
    }
    package_unmask { $name:
      version => $assigned_unmask_version,
      slot    => $unmask_slot,
      target  => $assigned_unmask_target,
      notify  => [Exec["rebuild_${atom}"], Package[$name]],
    }
  }
  else {
    package_unmask { $name:
      ensure => absent,
      target => $assigned_unmask_target,
      notify => [Exec["rebuild_${atom}"], Package[$name]],
    }
  }

  $rebuild_command = $removing ? {
    true  => '/bin/true',
    false => "${portage::emerge_command} --changed-use -u1 ${atom}",
    default  => '/bin/false Should-Not-Trigger', # This should not happen.
  }

  exec { "rebuild_${atom}":
    command     => $rebuild_command,
    refreshonly => true,
    timeout     => 43200,
    # Emerge inherits the path, so it must be valid.
    path        => ['/usr/local/sbin','/usr/local/bin',
    '/usr/sbin','/usr/bin','/sbin','/bin'],
  }

  package { $name:
    ensure => $ensure,
  }
}
