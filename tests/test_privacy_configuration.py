import plistlib
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
ENTITLEMENTS = ROOT / "DynamicIsland" / "DynamicIsland.entitlements"
PROJECT = ROOT / "DynamicIsland.xcodeproj" / "project.pbxproj"
INFO_PLIST = ROOT / "DynamicIsland" / "Info.plist"
CI_WORKFLOW = ROOT / ".github" / "workflows" / "ci.yml"
UPSTREAM_UPDATE_KEY = "q2YQaJ1umGkaIJWMGN9Isj5fx/YlUtxnzHEBqFtfZcg="


class PrivacyConfigurationTests(unittest.TestCase):
    def test_the_app_does_not_ask_for_the_camera(self):
        entitlements = plistlib.loads(ENTITLEMENTS.read_bytes())

        self.assertNotIn("com.apple.security.device.camera", entitlements)
        self.assertNotIn("NSCameraUsageDescription", PROJECT.read_text())

    def test_automation_is_limited_to_the_music_players(self):
        project = PROJECT.read_text()
        entitlements = plistlib.loads(ENTITLEMENTS.read_bytes())

        self.assertNotIn("AUTOMATION_APPLE_EVENTS = NO;", project)
        self.assertEqual(
            ["com.spotify.client", "com.apple.Music"],
            entitlements["com.apple.security.temporary-exception.apple-events"],
        )

    def test_automation_usage_text_names_the_music_players(self):
        project = PROJECT.read_text()

        self.assertEqual(
            2,
            project.count(
                'INFOPLIST_KEY_NSAppleEventsUsageDescription = "Simple Notch uses AppleScripts to control Spotify and Apple Music.";'
            ),
        )

    def test_full_access_reminder_api_has_matching_usage_text(self):
        project = PROJECT.read_text()

        self.assertEqual(
            2,
            project.count("INFOPLIST_KEY_NSRemindersFullAccessUsageDescription ="),
        )

    def test_updates_never_point_at_the_upstream_app(self):
        info = plistlib.loads(INFO_PLIST.read_bytes())

        self.assertNotIn("Ebullioscopic", info.get("SUFeedURL", ""))
        self.assertNotEqual(UPSTREAM_UPDATE_KEY, info.get("SUPublicEDKey"))
        self.assertNotIn("com.Ebullioscopic", PROJECT.read_text())

    def test_ad_hoc_builds_carry_no_mach_services_entitlement(self):
        entitlements = plistlib.loads(ENTITLEMENTS.read_bytes())

        self.assertNotIn("com.apple.security.mach-services", entitlements)

    def test_ci_checks_the_privacy_configuration(self):
        workflow = CI_WORKFLOW.read_text()

        self.assertIn("python3 -m unittest tests.test_privacy_configuration", workflow)


if __name__ == "__main__":
    unittest.main()
