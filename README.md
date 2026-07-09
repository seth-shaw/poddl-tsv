# Podcast Downloader

Combines [`poddl`](https://github.com/freshe/poddl) and `wget` using a shell script to download all the podcasts listed in a tab-delimited file.

The TSV file has three columns:

1. download directory
2. title
3. RSS feed URL

E.g.

```tsv
show1	Show One	https://example.com/show1.rss
show2	Show Two	https://example.com/show2.rss
```

The directory column may be absolute or relative. Relative paths are resolved relative to the TSV file location.

The script (`download_podcasts.sh`)

1. creates the target directory if needed
2. saves a timestamped copy of the RSS feed into that directory
3. runs `poddl` against the feed and writes new episodes into the same directory, stoping when `poddl` reaches an already-existing file

## Using Docker

1. Build the image: `docker build -t podcast-downloader .`
2. Run the container, passing the path to the TSV file: `docker run --rm -v "$PWD:/data" podcast-downloader /data/podcasts.tsv`
