# Environment profiles

Create a directory such as `profiles/work/` or `profiles/server/` and put only the files that should override the base configuration there. Deploy it with `--profile work` (or `YAZI_PROFILE=work`). Overlay files are copied into the target Yazi config directory after the base files.
