# TAB App Clip

The native screen opens a specific demo table and loads its menu from the same `tab-tables.json` the TAB web build emits. Selecting an item opens the existing ordering flow in the clip. Android and other browsers use the same table URL directly. The web, clip and full iOS app share a catalog. Each keeps its own local demo orders.

| Example table URL | Venue |
| --- | --- |
| `https://tab.orangetoweranalytics.com/?table=a7k2` | House of Yes · Table 12 |
| `https://tab.orangetoweranalytics.com/?table=m3p8` | Elsewhere · Table 4 |

The host in these URLs is the proposed deployment host. The names and prices are sample data. These flows simulate orders and payments.

## Prepare the table links

1. Configure the final HTTPS hostname in [TAB/Release.xcconfig](TAB/Release.xcconfig). Deploy the contents of `dist/` to the **root** of that hostname, including `tab-tables.json`. You can check the browser path on any static host with `/?table=a7k2`.
2. Once you have the Apple Developer Team ID and registered bundle IDs, build with `TAB_APP_CLIP_APP_ID=YOURTEAMID.com.orangetoweranalytics.tab.Clip npm run build`. Use the actual 10-character Team ID and the App Clip bundle ID. The build adds `dist/.well-known/apple-app-site-association`. Keep that file in the upload and serve it as `application/json` over HTTPS with no redirect.
3. Generate a printable table sign with `npm run table-sign -- 'https://tab.orangetoweranalytics.com/?table=a7k2' table-12.svg`. Replace the host before printing if it differs. Write the **same URL** to a blank NFC sticker as a single NDEF URL record and place the sticker behind the sign. Configure the production host before printing or locking tags.

## Test on iPhone before publishing

1. Open `TAB.xcodeproj` in Xcode on a Mac. Set the Apple Developer team under **Signing & Capabilities** for both `TAB` and `TABClip`. The App Clip bundle ID uses the full app ID with `.Clip` appended. Leave both targets on the same team.
2. Run the `TABClip` scheme on the development iPhone. In **Settings → Developer → Local Experiences**, register the deployed table URL, the clip bundle ID, the **Open** action, and [AppClipCard.png](AppClipCard.png). The local experience controls the card on that test iPhone. The native menu still needs to reach the public HTTPS host.
3. Return to the Home Screen and tap the physical tag, then repeat by scanning the printed QR from Camera. Tap **Open**, verify the venue and table, select a drink, and check that the demo order keeps the table label. Repeat the scan with the second table to verify routing. Test the same sign in an Android browser.
4. Remove the local experience before testing the App Store Connect setup.

[Apple’s App Clip testing guide](https://developer.apple.com/documentation/appclip/testing-the-launch-experience-of-your-app-clip)

## Release through Apple

Archive the **TAB** scheme and upload the full app, which embeds the clip. In App Store Connect, configure the default App Clip experience, then an advanced experience using your root URL as the matching prefix for the table links. Use the supplied 1800 × 1200 card image, a subtitle such as “Open your table’s menu,” and the **Open** action. Check the associated domain status, submit both targets in the same app build, and test a tag on an iPhone with neither the development clip nor the full app installed after approval.

[Apple’s launch configuration guide](https://developer.apple.com/documentation/appclip/configuring-the-launch-experience-of-your-app-clip) · [Apple’s distribution guide](https://developer.apple.com/documentation/appclip/distributing-your-app-clip)
