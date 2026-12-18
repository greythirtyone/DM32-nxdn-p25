# Weekly DM32 firmware

Keep `custom` as the default branch and enable Actions on the fork. Every Monday at 10:23 UTC, **Weekly DM32 firmware** checks the latest published stable release of donttellmeimcute/DM32-nxdn-p25. It also attempts to sync the independent `main` mirror through GitHub. A mirror warning does not block updates. The candidate uses the release tag directly.

Under **Actions → Weekly DM32 firmware → Run workflow**, choose `custom`. Select **Check upstream merge only** to check for conflicts without publishing or pushing anything. A normal manual run rebuilds even if the commit already has a release. It leaves an existing published release intact.

The runner merges in a disposable checkout, preserving this fork's workflows and merge script. A read-only build job compiles the full preset, runs stack checks, the settings and PIN regression suite and the simulated loader, then validates the application image. A separate publishing job promotes the tested commit to `custom` and `stable` together and publishes `DM32-pin2.bin` plus `SHA256SUMS` on a release named `pin2-<12 commit characters>`. No stock firmware, personal backups or proprietary codec are required by CI. Merge a compatible codec locally before installation.

Failed update runs open or update a GitHub issue mentioning the fork owner. Check-only runs skip issue notifications. Merge conflicts stop promotion. To resolve one, use a clean disposable checkout of custom, fetch the upstream release tag and run `bash tools/merge_weekly.sh FETCH_HEAD`. Resolve the reported source conflicts, retaining the startup-reset patch and its tests. Commit and push the result to custom, then run the workflow again. A failed release upload after promotion is retried on the next run. Branch rules must permit Actions to fast-forward custom and stable.

Automated tests do not establish hardware compatibility. Back up channels before installing and read [the reset behavior](STARTUP-RESET.md) before enabling any destructive options.
