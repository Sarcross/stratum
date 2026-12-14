# ADR-016: VirtualBox Guest Additions during bootstrap

## Status

Accepted by the maintainer on 2026-12-12 as an extension to PLAN-0002.

## Context

The disposable Lubuntu VM needs clipboard and file exchange before the
initial framework release exists. A release download can legitimately
fail with HTTP 404 during M2 testing.

## Decision

Extend [ADR-002](0002-lightweight-bootstrapper.md) with one conditional
bootstrap responsibility. On detected Ubuntu VirtualBox guests, establish
the distribution's Guest Additions before retrieving Stratum. Use the
existing authenticated package policy and preserve manual Oracle installs.
No host policy changes, automatic reboot or user group changes are included.

## Consequences

Guest packages persist after download failures. The configured Ubuntu
repositories must supply compatible packages. Installation failures stop
bootstrap. Activating clipboard and file sharing depends on the host
settings, guest session and installed versions. Other platforms retain
the existing bootstrap scope.
