# Droplomart Autopilot (Android)

Claude-এর Droplomart Autopilot idea অনুযায়ী internal order/workflow app:
Owner/Manager/Employee login, dashboard, order pipeline
(New → Assigned → Call Confirm → Courier Booking → Shipped → Delivered/Cancelled/Returned),
team performance, আর ৭টা workflow module-এর report
(Security, Supplier products, GSC, SEO, Order transfer, Steadfast tracking, Facebook ads)।

Build: GitHub Actions (`.github/workflows/build-apk.yml`) — Flutter 3.35.7,
Java 17, emulator launch smoke test পাশ করলেই artifact APK।
Package: `com.droplomart.droplomart_autopilot`
