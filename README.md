# Podcast downloader container

## What it does

The script reads a TSV file with three columns:

1. download directory
2. title
3. RSS feed URL

For each row it:

- creates the target directory if needed
- saves a timestamped copy of the RSS feed into that directory
- runs `poddl` against the feed and writes new episodes into the same directory
- stops when `poddl` reaches an already-existing file, so it avoids re-downloading files you already have

## Files

- `Dockerfile` - builds `poddl` and prepares the runtime image
- `download_podcasts.sh` - reads the TSV and downloads feeds/episodes

## TSV format

Use tab-separated values, one podcast per line:

```tsv
show1	Show One	https://example.com/show1.rss
show2	Show Two	https://example.com/show2.rss
```

The directory column may be absolute or relative. Relative paths are resolved relative to the TSV file location.

## Build the image

From the directory containing this package:

```bash
docker build -t podcast-downloader .
```

## Run it

Mount a directory that contains your TSV file and where you want downloads to land.

Example:

```bash
docker run --rm \
  -v "$PWD:/data" \
  podcast-downloader /data/podcasts.tsv
```

If your TSV points at subdirectories under `/data`, those folders will be created automatically.

## Notes

- The image includes `wget` for capturing the RSS feed snapshot.
- `poddl` is built from source during image build.
- Timestamped RSS snapshots are named like `rss-2026-07-09_13-45-00.xml`.
