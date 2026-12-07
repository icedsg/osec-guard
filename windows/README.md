# Windows

Windows 10, 11, and Server 2019+ are supported. These files use `netsh`, `wevtutil`,
and `schtasks`; there is no PowerShell dependency.

1. Open an elevated Administrator Command Prompt.
2. Run `check.bat` and review its read-only output.
3. Apply a baseline with `apply.bat 3389 443` (replace the ports with the services you need).
4. Install failed-logon monitoring with `install-ban-task.bat`.

`apply.bat` exports the existing firewall policy under `%ProgramData%\osec-guard` before
enabling the firewall, blocking inbound traffic by default, allowing the listed TCP ports,
keeping a listening RDP port 3389 open, and enabling dropped-packet logging. It writes an
undo helper in the same directory. `ban-failed-logons.bat` reads Security event 4625 from
the last ten minutes, skips private/local addresses, blocks addresses with five or more
failures, and appends `time ip rdp attempts` to `bans.log`.

Run `undo.bat` from an elevated prompt to restore the newest saved policy and remove
`osec-guard-*` rules. Keep a second administrative session or console available when
changing a remote firewall. Do not run apply, undo, or the ban script until you have
reviewed the check output.
