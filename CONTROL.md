Control Level Documentation
============================

The variable portage::control_level allows to change how puppet exactly
handles portage on one specific host. The overall intent and the
way to specify objectives should remain the same. However, the precise
way how these are achieved and additional, unspecified assumptions and
constraints may change.

Control level 0 corresponds to the current, historical behaviour of this
module and is default. The default must only change on major version
releases.

Larger values are intended to allow for more Gentoo-native handling of
installations. The value can be set per host.

Control Level 0
----------------

    portage::control_level: 0

This is the historical behaviour and should remain unchanged for
compatibility.

Control Level 1
----------------

### Intent

The overall intent of level 1 is to pin as few package versions as
possible, and allow for regular world updates and depclean, as well as
changed-use and subslot-triggered rebuilds. We try to cleanly separate
Puppet-controlled and host-native configuration.

### world

Packages installed by puppet are added to a custom set puppet-world,
which is included in @world-sets. The world file is not touched by
puppet anymore, neither directly nor indirectly.

### Version requirements






See Also
--------

  * man 5 portage: http://www.linuxmanpages.com/man5/portage.5.php
  * man 5 ebuild: http://www.linuxmanpages.com/man5/ebuild.5.php

