# Make ChirandBird discoverable on every search engine

The site includes a descriptive `<title>` and meta description, `robots` index/follow directives, Open Graph and Twitter metadata, Schema.org `VideoGame` JSON-LD (with `ChirandBird` and alternate names), an image-enabled `sitemap.xml`, a `robots.txt` allowing all crawlers, and Google's verification file (`googlea41cd2ce36f65865.html`).

Code signals make the site crawlable, while each search engine controls when and how it indexes the page. To get indexed across major search engines after publishing to GitHub Pages:

## 1. Google Search Console (Google Search)
1. Open [Google Search Console](https://search.google.com/search-console/).
2. Add a **URL prefix** property for `https://rajeshwarpathak.github.io/flappy-legends/`.
3. Verify ownership (using the existing `googlea41cd2ce36f65865.html` file or an HTML meta tag if Search Console requests a different token).
4. Open **Sitemaps** and submit `sitemap.xml`.
5. Use **URL Inspection** on `https://rajeshwarpathak.github.io/flappy-legends/` and click **Request Indexing**.

## 2. Bing Webmaster Tools (covers Bing, DuckDuckGo, Yahoo, Ecosia, and Copilot)
1. Open [Bing Webmaster Tools](https://www.bing.com/webmasters/).
2. Sign in and choose **Import from Google Search Console** (fastest) or add `https://rajeshwarpathak.github.io/flappy-legends/` manually and verify.
3. Submit `https://rajeshwarpathak.github.io/flappy-legends/sitemap.xml` under **Sitemaps**.
4. Use **URL Submission** to submit `https://rajeshwarpathak.github.io/flappy-legends/` directly.

## 3. Yandex Webmaster (optional, for Yandex)
1. Open [Yandex Webmaster](https://webmaster.yandex.com/) and add `https://rajeshwarpathak.github.io/flappy-legends/`.
2. Verify via HTML meta tag or file, then submit `sitemap.xml` under **Indexing > Sitemap files**.

## 4. Help crawlers find the site faster
- Set the **Website** field in your GitHub repository's **About** settings to `https://rajeshwarpathak.github.io/flappy-legends/`.
- Share the game URL on public profiles/posts so crawlers discover external backlinks (which engines like Brave Search and Google use for discovery and ranking).
