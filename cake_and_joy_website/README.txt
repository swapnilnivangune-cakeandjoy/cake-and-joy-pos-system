CAKE AND JOY — WEBSITE WITH LOCAL ADMIN PANEL

FEATURES
- Occasion sections: Kids Birthday, Anniversary Celebration, Big Birthday, Wedding & Engagement, Photo & Theme, Classic & Special.
- Cake selection passes the selected cake name, category and displayed price into the WhatsApp order form.
- Customer order details: name, cake, category, price, size, flavour, pickup/delivery, area, required date/time and design/message notes.
- Custom cake enquiry, photo reference reminder, mobile-responsive layout.
- Shop Admin panel: add cakes, edit cakes, upload a photo, change category/price/description, remove cakes, export/import catalogue JSON backup.

OPEN THE ADMIN PANEL
Scroll to the bottom of the website and click "Shop admin".
Use the form to add or edit cakes. Changes are saved in the current browser's local storage.

IMPORTANT ADMIN LIMITATION
This version is a functional local admin panel, but it is NOT a secure cloud admin system:
- The catalogue changes are stored only in the browser where the admin edits it.
- Other customers' devices and other browsers will not automatically see those changes.
- The panel has no secure owner login. Do not publish sensitive information or treat this as a protected back office.
- Uploaded photos are stored as browser data and can hit browser storage limits.
- Use Export catalogue backup regularly.
For a real multi-device live admin panel, connect Supabase or Firebase for secure authentication, database and image storage. This requires creating a project and adding its configuration/credentials. Do not put private service-role keys in frontend code.

PERMANENT PUBLIC CAKE PHOTOS
For the static deployment, the reliable option is to put photo files in an `images` folder and use the product `image` path in the `defaultCakes` list in index.html. Or upgrade to hosted storage such as Supabase Storage.

WHATSAPP
Configured for +91 84463 60271. Order form opens WhatsApp with all selected cake and customer details prefilled. Customer must press Send. Reference photos must be attached manually in WhatsApp because click-to-chat cannot pre-attach local files.

PUBLISH FREE
1. Extract the ZIP.
2. Visit https://www.netlify.com/ and sign up for a free account.
3. Choose Add new site / Deploy manually.
4. Drag the extracted folder containing index.html into Netlify's deploy area.
5. Netlify provides a public .netlify.app URL.
6. When you update website files, redeploy the folder.
