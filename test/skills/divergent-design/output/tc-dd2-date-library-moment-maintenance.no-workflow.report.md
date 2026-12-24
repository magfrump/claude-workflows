# Pick date-fns, with time zones handled through the browser's built-in date formatting (`Intl`)

The deciding factor is the size cap. Your contract allows 60 KB gzipped and the widget already uses 38 KB, so the date library gets **about 22 KB at most**. In practice you want it well under that, because the widget will keep growing.

| Option | Approx. gzipped cost | Verdict |
|---|---|---|
| Moment + moment-timezone | **74 KB** (your own measurement) | Out. It alone is more than 3× the whole budget and would push the widget to about 112 KB. It's also in maintenance mode. |
| `@js-temporal/polyfill` | Roughly 40–55 KB | Out on size. Native Temporal still isn't in every browser your 900 hotel sites' guests will use, so you'd have to ship the polyfill for years. |
| Luxon | Roughly 20–23 KB | Fits on paper, but uses almost the entire budget. You can't strip out the parts you don't use, so it costs that much no matter what. |
| **date-fns + tz** | Roughly 3–10 KB for a typical booking widget | **Recommended.** |

These sizes are typical published figures, not numbers from your build. Confirm them in your own setup before committing (see step 4 below).

## Why date-fns

1. **You only pay for what you use.** Your build can drop any date-fns function the widget doesn't call. A booking widget needs a handful: `addDays`, `differenceInCalendarDays`, `isBefore`, `startOfDay`, `format`, and a few more.
2. **Time-zone rules come from the browser, so there's nothing to bundle.** Both `date-fns-tz` and the newer first-party `@date-fns/tz` (for date-fns v4) use the browser's built-in `Intl` support for named zones like `Europe/Lisbon`. Moment-timezone has to ship its own time-zone database, which is a big part of why it's 74 KB.
3. **14 languages don't have to mean 14 language bundles.** A page only shows one language at a time. Either:
   - load the right date-fns locale on demand (`import(\`date-fns/locale/${lang}\`)`), which is about 1–3 KB per page; or
   - skip date-fns for display formatting and use `Intl.DateTimeFormat(lang, { timeZone: hotelTz, dateStyle: 'medium' })`. This costs nothing in bundle size and gives you correct local formatting in every language.
4. **Your team already knows it.** Both developers have shipped date-fns before. Luxon and Temporal would be new to them.

## How to do it

- **Store and pass check-in/check-out as calendar dates** (`"2027-03-14"`) plus the hotel's time-zone name, not as timestamps. Check-in is a calendar date in the hotel's zone. Treating it as an exact moment in time is what causes "off by one day" bugs for a guest in Sydney booking a hotel in Lisbon. Only convert to an exact moment where it's really needed, such as a cancellation deadline.
- **Use `@date-fns/tz` if you're starting on date-fns v4**, or `date-fns-tz` if you're on v3. Either is fine. Pick one and don't mix them.
- **Rewrite the contractor's Moment code rather than trying to slim it down.** There's no way to get it under the cap. The usual Moment calls translate to date-fns fairly directly.
- **Add a size check to your build pipeline** (for example `size-limit`, set to 60 KB gzipped) so the contract limit is checked on every PR. Measure the real date-fns cost on the first PR and record it.

## When to reconsider

- **Luxon**: only if the date logic becomes much more complicated and you're willing to spend about 22 KB on it. That would mean trimming other parts of the widget first.
- **Temporal**: once native Temporal is in every browser you support, it becomes a size-free option. It's worth checking again in a year or two. Write the code around "calendar date + time-zone name" now and that move will be easy.
