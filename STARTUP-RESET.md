# DM-32UV startup reset

Version e4456f9b-pin2. Built from v2026.12.17-e4456f9b with the full preset. The build script applies integration/current/startup-reset.patch to the prepared RadioFoundry tree. Use the release's C-SKY toolchain and run `python3 tools/build_current.py`. The resulting application needs the radio's compatible codec before installation.

## Settings → My radio

Installation preserves the codeplug. Previous settings-only reset options do not carry over. Set a startup PIN if needed and configure the desired options again. Each new menu action requires that PIN. Physical keypad only.

- **Set duress reset PIN** takes a different PIN of the same length, entered twice. Use **Remove duress PIN** to disable. Changing the startup PIN also removes the duress PIN.
- **Reset on 3 wrong PINs** toggles the three-strike rule. Complete submissions with OK count across power cycles. A successful startup clears the counter.
- **Reset after 30 seconds** toggles a deadline measured from the first displayed startup prompt. Partial input and retries do not extend it. Submit the correct PIN with OK before the deadline.
- Each toggle prompt says whether entering the PIN will enable or disable the option. Back out without entering digits to cancel. Removing the startup PIN disables all three options.

## What a trigger removes

All three triggers restore radio settings defaults and delete the active RadioFoundry codeplug. This includes the callsign, DMR ID, custom channels, zones, contacts, RX group lists, system records, codeplug keys and custom splash. The duress PIN shows the ordinary “Incorrect PIN” message. Wait for the reset to finish before entering the normal PIN. Flash writes can briefly delay keypad response. An interrupted deletion resumes at the PIN gate once its pending flag has been committed.

The startup PIN, CPS read PIN, programming protection and voice encryption epoch survive. The reset options return to off. Reconfigure them after a reset. The original Baofeng storage, separate DMR ID directory, voice prompts and calibration remain untouched. The firmware may show built-in fallback channels after the programmed channels are gone. This is not forensic erasure. Older settings records, other storage areas and computer backups may still contain data.

The implementation uses a domain-separated 40-bit salted verifier in the former DMR ID override and a padding byte. The final padding byte stores the opt-in marker, flags and failure count. The settings record stays at 472 bytes. The new marker prevents an old settings-only rule from silently becoming destructive. A failed flash write can prevent an attempt or pending flag from persisting. Failed resets retry while locked.

Run `make -C build/current/tests/host settingsTest && build/current/tests/host/settingsTest` after preparing the source. Tests cover four- and six-digit credentials, persistence, timeout boundaries, retained locks, interrupted erasure, codeplug ranges and guard bytes outside those ranges.
