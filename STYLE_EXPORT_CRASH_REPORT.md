# Style Export Crash Report

## Summary

- Repository: darktable `release-5.4.1`
- Platform: Windows
- Binary used for reproduction: `build-5.4.1-debug/bin/cli/darktable-cli.exe`
- Repro input: Hudson River timelapse `unprocessed` directory
- Repro style: `sunsets_2025-12-04_00`
- Result: reproducible `SIGSEGV` in the export path while applying style items during export

The first real crash happened after successfully exporting `_DSC0345_00.jpg`, while preparing the next image `_DSC0346.NEF` for output `_DSC0346_00.jpg`.

## Reproduction Harness

The run that captured the fault used the helper script in `logs/run-hudson-gdb-loop.ps1` and the resulting log in `logs/hudson-gdb-loop/run-0001.log`.

The script launches one fresh `gdb` process per iteration with the exact export arguments from the VS Code launch configuration:

- input directory: `C:/Users/Chris/Pictures/Photography/Timelapse Projects/sunsets/+++2025-12-04 - Hudson River/unprocessed`
- output pattern: `C:/Users/Chris/Pictures/Photography/Timelapse Projects/sunsets/+++2025-12-04 - Hudson River/processed/$(FILE_NAME)_00.jpg`
- style: `sunsets_2025-12-04_00`
- core resource paths: `--configdir`, `--datadir`, `--moduledir`, `--localedir`

## Trace Excerpt

```text
3419.3899 [export_job] exported to `.../processed/_DSC0345_00.jpg`
3424.3273 [dt_dev_load_raw] loading the image. took 4.936 secs (7.859 CPU)

Thread 1 received signal SIGSEGV, Segmentation fault.
0x00007ffa795df429 in dt_ioppr_update_for_style_items
  at C:/Users/Chris/Documents/Projects/darktable/src/common/iop_order.c:1654
1654          memcpy(n->operation, si->operation, sizeof(n->operation));

#0  dt_ioppr_update_for_style_items ... src/common/iop_order.c:1654
#1  dt_imageio_export_with_flags ... src/imageio/imageio.c:1146
#2  dt_imageio_export ... src/imageio/imageio.c:1017
#3  store ... src/imageio/storage/disk.c:504
#4  main ... src/cli/main.c:825
```

At the failing frame, `dt_imageio_export_with_flags()` was exporting image `346` of `378`, with:

- source file: `_DSC0346.NEF`
- output file: `.../processed/_DSC0346_00.jpg`
- style: `sunsets_2025-12-04_00`
- `style_overwrite = 1`

## Root Cause

`src/imageio/imageio.c` loads the selected style with:

```c
GList *style_items = dt_styles_get_item_list(format_params->style, FALSE, -1, TRUE);
dt_ioppr_update_for_style_items(&dev, style_items, appending);
```

The mismatch is in the data being copied inside `dt_ioppr_update_for_style_items()`:

- `dt_style_item_t.operation` is a heap string (`gchar *`) in `src/common/styles.h`
- `dt_style_item_t.multi_name` is also a heap string (`gchar *`) in `src/common/styles.h`
- both are populated with `g_strdup()` in `src/common/styles.c`
- `dt_iop_order_entry_t.operation` is a fixed buffer `char operation[20]` in `src/common/iop_order.h`
- `dt_iop_order_entry_t.name` is a fixed buffer `char name[25]` in `src/common/iop_order.h`

Before the fix, the code did this:

```c
memcpy(n->operation, si->operation, sizeof(n->operation));
memcpy(n->name, si->multi_name, sizeof(n->name));
```

That copy is unsafe because `si->operation` and `si->multi_name` point to heap allocations whose length is only as long as the actual string plus the terminator. If the string is shorter than the destination buffer, `memcpy()` reads past the end of the heap allocation. That makes this an out-of-bounds read, which explains why the failure is intermittent and heap-layout dependent.

## Fix Applied

`src/common/iop_order.c` now uses bounded string copies instead:

```c
g_strlcpy(n->operation, si->operation ? si->operation : "", sizeof(n->operation));
n->instance = si->multi_priority;
g_strlcpy(n->name, si->multi_name ? si->multi_name : "", sizeof(n->name));
```

This matches the rest of `iop_order.c`, which already uses `g_strlcpy()` for other `operation` and `name` assignments.

## Non-Root-Cause Noise Observed

The captured run also emitted these warnings before the crash:

- `amdocl32.dll` shared-library mapping warnings from `gdb`
- missing Lensfun database warnings

Those warnings occurred well before the failure and do not match the actual crashing stack.

## Similar-Code Audit

I searched the `src` tree for similar fixed-buffer string copies.

- I found one superficially similar site in `src/common/database.c`:

```c
memcpy(item->operation, operation, sizeof(item->operation));
```

- That path is not the same bug. Its source is a local bounded buffer:

```c
char operation[20] = { 0 };
```

so the copy is array-to-array at the same width, not heap-string-to-fixed-buffer.

- I also found `src/common/iop_order.c` copies for `op_prev` and `op_next`, but those are also fixed-array-to-fixed-array copies.

- I did not find another matching `memcpy()` into `operation`, `name`, or `multi_name` fixed buffers with the same overread risk.

## Validation Status

- The crash was reproduced from the restored log and traced to a concrete source line.
- The source fix is present in `src/common/iop_order.c`.
- End-to-end sanitize validation then required clearing a long series of unrelated blockers before the original style-copy crash site could be retested. The files touched along that path included:

  - `src/common/cache.c`
  - `src/common/darktable.h` / `src/common/darktable.c`
  - `src/common/collection.c` / `src/common/selection.c`
  - `src/common/opencl.c`
  - `src/develop/develop.c`
  - `src/develop/format.h` / `src/develop/format.c`
  - `src/common/mipmap_cache.c`
  - `src/develop/imageop.c` / `src/libs/history.c`
  - `src/common/imagebuf.h`
  - `src/iop/lowpass.c`
  - `src/common/math.h`
  - `src/iop/rgbcurve.c`, `src/iop/tonecurve.c`, `src/iop/rgblevels.c`, `src/iop/levels.c`, `src/iop/colorzones.c`
  - `src/iop/crop.c`
  - `src/develop/pixelpipe_hb.c`
  - `src/iop/hlreconstruct/opposed.c` / `src/iop/hlreconstruct/segbased.c`
  - `src/common/fast_guided_filter.h`
  - `src/common/gaussian.c`
  - `src/iop/cacorrectrgb.c`
  - `src/common/metadata.h` / `src/common/metadata.c`
  - `src/imageio/format/jpeg.c`

- One validation nuance also mattered: `cmake --build build-5.4.1-sanitize --target darktable-cli --clean-first` removed runtime plugin DLLs without rebuilding them, so a full sanitize-tree rebuild was sometimes required to restore `build-5.4.1-sanitize/lib/darktable/plugins/*.dll` after header or inline-helper changes.

- Final sanitize validation used the same Hudson River export command against `build-5.4.1-sanitize/bin/cli/darktable-cli.exe` and completed with exit code `0`.
- The final sanitize log in `logs/hudson-sanitize-validation.log` contains no `runtime error:`, `SUMMARY: UndefinedBehaviorSanitizer`, or non-zero exit marker lines.
- The run exported successfully past the original crash point: `_DSC0346_00.jpg` was written at log line `8335`.
- The same run continued through the end of the batch and the last logged export is `_DSC0378_00.jpg` at log line `9103`.
- At completion, the validation output directory held `379` JPEGs. The extra file count is explained by the first export being written as `_DSC0001_00_01.jpg`, followed by the normal sequence through `_DSC0378_00.jpg`.
- That means the original `dt_ioppr_update_for_style_items()` overread is fixed at source and has now been exercised under sanitizer well beyond the former `_DSC0346.NEF` failure point.