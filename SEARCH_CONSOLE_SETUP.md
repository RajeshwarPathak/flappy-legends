# Make Flappy Legends discoverable on Google

The site now has a descriptive title and summary, structured game metadata, a sitemap, and a `robots.txt` that allows search crawlers. These are discovery signals, not a guarantee or instant listing.

After the updated site is published:

1. Open [Google Search Console](https://search.google.com/search-console/).
2. Add a **URL prefix** property for `https://rajeshwarpathak.github.io/flappy-legends/`.
3. Choose the **HTML tag** verification method. Add Google's supplied `google-site-verification` meta tag inside the `<head>` of `index.html`, publish the change, then click **Verify** in Search Console. Keep the tag in the page.
4. In the property's **Sitemaps** section, submit `sitemap.xml`.
5. Use **URL Inspection** on the homepage and request indexing.

Google controls when and whether a page is indexed. Crawling and search results can take days or longer. The game is hosted on GitHub Pages; no private Google token is needed in this repository. Do not share your Google account password or verification access with anyone.
