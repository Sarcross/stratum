# ADR-017: Trust the host package configuration during bootstrap

## Status

Accepted by the maintainer on 2026-12-16 for v0.1.0. Complements
[ADR-013](0013-apt-fast-package-acquisition.md) and
[ADR-015](0015-sudo-authorization-lifecycle.md). Both remain in force,
as does [ADR-016](0016-virtualbox-guest-additions.md).

## Context

The previous bootstrapper interpreted APT source files, index records, transaction
summaries and individual candidate versions. The checks can reject inactive
source lines and unrelated repositories. A simulation cannot freeze a
later installation. Existing APT-Fast configurations also have to match
Stratum's expectations even when the administrator deliberately chose them.

## Decision

Assume a working host with authenticated APT sources and trusted system
administration. Let APT select candidates and resolve dependencies.
Request only missing prerequisites, forbid removals and permit dependency
upgrades required by that installation. Never request a general upgrade,
modify sources or keys, weaken authentication or retry a failed transaction
with weaker options. Keep package confirmation automatic for these fixed
requests. Report package failures and stop.

Reuse an administrator-managed APT-Fast in a trusted standard system
location. Preserve its configuration and cache. The administrator is
responsible for its provenance, configuration safety, compatibility with
apt-get and support for the requested installation restrictions. Never
choose a user-supplied executable or inherit downloader overrides.

For a new installation, retain the reviewed upstream revision and SHA-256,
protected publication, fixed configuration and private cache from
[PLAN-0002 §9.2](../plans/0002-bootstrapper.md#92-external-dependencies).
Do not adopt unrelated partial files or overwrite local changes.

Keep interactive sudo authentication and periodic noninteractive refresh.
Report refresh failure promptly. Let each privileged operation establish
whether authorization still works through its own noninteractive sudo
invocation. Unprivileged stages may continue after refresh loss.

## Consequences

Third-party packages selected by host policy and necessary dependency
upgrades can now participate. Stratum cannot certify a host's trust
settings or an existing wrapper's behaviour. Use a correctly administered
host. Stratum still verifies downloads it installs itself and protects
existing files. This decision replaces the stricter policies from
PLAN-0002 together with the
[contract amendments](../contracts/simplification.md).
