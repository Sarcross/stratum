# ADR-012: Tar.gz Distribution Format

## Status

Accepted

## Context

Stratum uses a multi-script modular architecture requiring multiple
files and directories to be distributed together.

The distribution format must preserve the framework's directory
structure and relevant Unix file metadata while remaining
compatible with minimally provisioned Debian-based Linux systems.

The bootstrapper should not require a specialized archive format
or development runtime to extract the provisioning framework.

## Decision

Stratum release artifacts will use the gzip-compressed tar archive
format.

The standard release artifact filename will be:

    stratum.tar.gz

The archive will contain the files and directory structure required
to execute the provisioning framework.

Archive extraction will use standard tar and gzip utilities.

Release archives should preserve relevant executable permissions
and relative directory relationships.

The bootstrapper will extract release archives into a private
temporary working directory.

Archive validation and extraction safety requirements are governed
by ADR-009.

Release versioning and selection are governed by ADR-004 and
ADR-010 respectively.

## Consequences

### Positive

- Uses widely available Linux archive utilities.
- Supports efficient distribution of multiple files.
- Preserves relevant Unix file permissions.
- Preserves the modular repository structure.
- Avoids specialized extraction dependencies.
- Provides a single distributable release artifact.

### Negative

- Requires tar and gzip availability.
- Requires a release packaging process.
- Archives must be validated before execution.
- Extraction introduces temporary filesystem requirements.

The archive format is intended for framework distribution rather
than distribution of all external provisioning dependencies.
