# BAZSET standard Pocket release checklist

Apply this process to every new public core or update. The owner expressly requested this release sequence on December 12, 2026.

1. Freeze the exact owner-tested bitstream and source revision; record the real hardware outcome and any timing or other qualification caveats. Do not silently rebuild a confirmed bitstream.
2. Stage buildable corresponding HDL, licence and attribution, verification sources, metadata and build instructions; no original game ROMs or generated ROM payloads in public repositories, assets or ZIPs.
3. Build the approved native Windows BAZSET GUI ROM Builder from the shared template. Validate user-owned source archive CRCs, expected output size and hash, correct SD location, GUI startup and no embedded ROMs. Keep private owner test assets separate.
4. Use owner-approved authentic high-contrast grayscale 521 x 165 title logo centered on black, matching the collection; verify the 171,930-byte platform image reversibly matches it. Include the separate BAZSET core icon and About branding, credit the artwork source. Obtain artwork approval before public publication.
5. Stage root-layout installable ROM-free ZIP with core definitions, compressed bit-reversed FPGA image, platform metadata/art, Assets placeholders, GUI builder, START_HERE, applicable licenses. Check structure, exact case/filenames, cartridge_adapter integer, checksum and ZIP CRC. Compare the bitstream checksum to the owner-tested baseline.
6. Run the current Library validator against the exact deliverable. Require exit code 0; keep receipt, review warnings, never claim a pass if missing. Keep timing caveats distinct from package validation.
7. Write game README using existing illustrated game-page standard, link ZIP, guide, actual controls/build, caveats and upstream credits. Update root README, WHATS_NEW, compatibility dashboard, ROM Builder guide and arcade website. Run catalogue sorter and --check. Verify links and public status.
8. Audit staged git diff and all archive members for ROM leaks; push source, metadata, approved art, public ZIP and documentation to bazset/OpenFPGA_BAZSET main. Verify the downloaded ZIP SHA-256 and deployed Pages site.
9. Check Library tracked source and core inventory and existing issues. For a new core, after owner authorization create exactly one New Core issue with repository slug and exact case-sensitive ZIP path. For an existing core, update existing path, never file a duplicate. Inspect validation job and actual inventory; mark pending until registered.
10. Preserve final receipt with build/source/ZIP/builder/art checksums, owner hardware result, formal qualification caveats, commit, Pages URL and Library issue/registration status. Do not publish private media or copyrighted ROMs.

For engineering, continue to apply Golden Rule 50 and the project-specific testing rules. For new Pocket work include a mappable pause where qualified and support reset-free game switching for applicable multi-cores; document limitations rather than claim unsupported features.
