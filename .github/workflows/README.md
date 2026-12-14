# Jashu's Little World - GitHub Android APK builder

This is a Flutter prototype. It has NOT been compiled or device-tested here. YouTube embeds and parent controls require real-device testing and further hardening before child use.

## Build APK on GitHub (no local Flutter installation)
1. Create a **private** repository on github.com (e.g. `jashus-little-world`).
2. Upload the **contents of this ZIP** to the repository root, including the hidden `.github/workflows/android-apk.yml` file. The simplest reliable method is GitHub Desktop or `git`, because browser ZIP upload does not automatically extract the archive.
3. Go to **Actions** > **Build Android APK** > **Run workflow** (or push to `main`).
4. Wait for the workflow. Open the successful run and download the `jashus-little-world-android-apk` artifact ZIP.
5. Extract `app-release.apk` from the artifact and install it on your Android phone. Android may ask you to allow installs from the app you used to open it.

## Notes
- This build uses Flutter's generated Android scaffold and its default debug signing setup for local testing. The APK is NOT Play Store release-signed with your own production key.
- If GitHub reports a build failure, open the failed step and share the log to troubleshoot. No build can be guaranteed before it runs.
- The YouTube player requires internet. Parent-approved video IDs are stored on device. This is not an offline video service.
- Do not treat the current parental gate as a security-certified child lock.
- For Play Store publication, configure your own app ID, signing key, privacy policy, and complete child-safety compliance review.
