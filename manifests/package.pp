# @summary
#   Configures and install portage backed packages
#
# @param ensure
#   The ensure value of the package.
#
# @param use
#   Use flags for the package.
#
# @param keywords
#   Portage keywords for the package.
#
# @param accept_keywords
#   Portage accept_keywords for the package.
#
# @param target
#   A default value for package.* targets
#
# @param use_target
#   An optional custom target for package use flags
#
# @param keywords_target
#   An optional custom target for package keywords
#
# @param accept_keywords_target
#   An optional custom target for package accept_keywords
#
# @param mask_target
#   An optional custom target for package masks
#
# @param unmask_target
#   An optional custom target for package unmasks
#
# @param use_version
#   An optional version specification for package use
#
# @param use_slot
#   An optional slot specification for package use
#
# @param keywords_version
#   An optional version specification for package keywords
#
# @param keywords_slot
#   An optional slot specification for package keywords
#
# @param accept_keywords_version
#   An optional version specification for package accept_keywords
#
# @param accept_keywords_slot
#   An optional slot specification for package accept_keywords
#
# @param mask_version
#   An optional version specification for package mask
#
# @param mask_slot
#   An optional slot specification for package mask
#
# @param unmask_version
#   An optional version specification for package unmask
#
# @param unmask_slot
#   An optional slot specification for package unmask
#
# @example
#   portage::package { 'app-admin/puppet':
#     ensure       => '3.0.1',
#     use          => ['augeas', '-rrdtool'],
#     accept_keywords     => '~amd64',
#     target       => 'puppet',
#     mask_version => '<=2.7.18',
#   }
#
# @see `puppet describe package_use`
# @see `puppet describe package_keywords`
# @see `puppet describe package_accept_keywords`
# @see `puppet describe package_mask`
# @see `puppet describe package_unmask`
#
define portage::package (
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

  $args = {
    'ensure' => $ensure,
    'target' => $target,
    'use' => $use,
    'use_version' => $use_version,
    'use_slot' => $use_slot,
    'use_target' => $use_target,
    'accept_keywords' => $accept_keywords,
    'accept_keywords_version' => $accept_keywords_version,
    'accept_keywords_slot' => $accept_keywords_slot,
    'accept_keywords_target' => $accept_keywords_target,
    'mask_version' => $mask_version,
    'mask_slot' => $mask_slot,
    'unmask_version' => $unmask_version,
    'unmask_slot' => $unmask_slot,
    'unmask_target' => $unmask_target,
  }

  if $portage::control_level == 0 {
    portage::package::level0 { $name: * => $args }
  } elsif $portage::control_level == 1 {
    portage::package::level1 { $name: * => $args }
  }
}
