# Master List

One to-do list for [the web](https://master-list.leolunelove.chatgpt.site) and Mac. Give each task a priority and tick it off when it’s done. Search includes completed tasks, and you can restore any of them.

[Download for Mac](https://github.com/leolunelove/master-list/raw/refs/heads/main/site/Master-List-Mac-1.0.3.zip) · [Offline HTML](https://github.com/leolunelove/master-list/raw/refs/heads/main/offline/Master-List.html) · [Releases](https://github.com/leolunelove/master-list/releases) · [Changelog](src/releases.json) · [Build instructions](src/BUILD.md)

![Master List with six sample tasks grouped by priority](preview/list.png)

## Using Master List

- Press Return to add a task. Click its name to edit it.
- Click the priority label to switch between High, Medium and Low. Sort by priority or newest first.
- Open Completed to restore a task.

The browser saves tasks in local storage. The Mac app keeps a separate copy in Application Support. To move a list, use **Export list** in the three-dot menu, then **Import list** in the other app. Keep the JSON file private.

## Running from source

The `site/` folder contains the ready-to-serve website and the Mac download for version 1.0.3. To preview it locally, run this from the repository root and open [the local site](http://127.0.0.1:8141/).

```sh
python3 -m http.server 8141 --bind 127.0.0.1 --directory site
```

To regenerate the standalone HTML and the hosted list from the same templates, use Node.js.

```sh
cd src
node build-web.cjs ../offline/Master-List.html ../site
```

To build the universal Mac app, run `bash src/build.sh` from the repository root on a Mac with the Swift toolchain and macOS SDK. The app runs on macOS 13 or later, on Apple silicon and Intel. This build is ad hoc signed and has no Apple notarisation. macOS may block downloaded copies.

The native app and both web versions share the release notes and credit links in `src/releases.json`. If you publish a new Mac version, update the download filename and version in `site/index.html` and replace the ZIP in `site/`.

Made by [Leo Lune](https://leolune.com/) · [Buy me a coffee](https://buymeacoffee.com/leolune)
