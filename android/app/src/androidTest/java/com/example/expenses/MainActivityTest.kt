package com.example.expenses

import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import androidx.test.ext.junit.rules.ActivityScenarioRule
import androidx.test.core.app.ActivityScenario
import androidx.test.espresso.Espresso
import androidx.test.espresso.matcher.ViewMatchers.isRoot
import androidx.test.espresso.matcher.ViewMatchers.isDisplayed
import androidx.test.espresso.assertion.ViewAssertions.matches
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue

/**
 * Instrumentation tests for the MainActivity.
 * Since this is a Flutter application, native Android views (besides the DecorView/root)
 * are not visible to Espresso. These tests focus on Android activity shell behavior,
 * lifecycle management, back press stability, and startup smoke testing.
 */
@RunWith(AndroidJUnit4::class)
class MainActivityTest {

    // ActivityScenarioRule launches MainActivity before each test and shuts it down after.
    @get:Rule
    val activityRule = ActivityScenarioRule(MainActivity::class.java)

    /**
     * TC_ESP_001: MainActivity launches successfully
     * Purpose: Verify that the Flutter Android activity launches without crashing.
     */
    @Test
    fun testMainActivityLaunchesSuccessfully() {
        activityRule.scenario.onActivity { activity ->
            assertNotNull("MainActivity should launch successfully and not be null", activity)
        }
    }

    /**
     * TC_ESP_002: App package opens correctly
     * Purpose: Verify that the correct Android package/activity is launched.
     */
    @Test
    fun testAppPackageOpensCorrectly() {
        val appContext = InstrumentationRegistry.getInstrumentation().targetContext
        assertEquals(
            "The launched package must match the expected application namespace",
            "com.example.expenses",
            appContext.packageName
        )
    }

    /**
     * TC_ESP_003: Root view is displayed
     * Purpose: Verify that the activity root/decor view is visible.
     */
    @Test
    fun testRootViewIsDisplayed() {
        // Espresso checks if the top-level root view is displayed
        Espresso.onView(isRoot()).check(matches(isDisplayed()))
    }

    /**
     * TC_ESP_004: Press back behavior does not crash app
     * Purpose: Verify app remains stable when Android back button is pressed.
     */
    @Test
    fun testPressBackBehaviorDoesNotCrashApp() {
        try {
            // Using pressBackUnconditionally to simulate system back press.
            // This verifies the activity finishes or handles the back press gracefully.
            Espresso.pressBackUnconditionally()
        } catch (e: Exception) {
            org.junit.Assert.fail("Pressing the back button threw an unexpected exception: ${e.message}")
        }
    }

    /**
     * TC_ESP_005: App survives basic lifecycle recreation if possible
     * Purpose: Verify activity handles recreation or basic lifecycle behavior without crash.
     */
    @Test
    fun testAppSurvivesLifecycleRecreation() {
        try {
            // Recreate the activity to simulate device configuration changes (e.g. rotation, low memory)
            activityRule.scenario.recreate()
            // Verify that the root view is still visible and active after recreation
            Espresso.onView(isRoot()).check(matches(isDisplayed()))
        } catch (e: Exception) {
            org.junit.Assert.fail("Activity recreation failed: ${e.message}")
        }
    }

    /**
     * TC_ESP_006: Smoke test for app startup
     * Purpose: Verify app startup completes within reasonable time.
     */
    @Test
    fun testSmokeTestForAppStartup() {
        val startTime = System.currentTimeMillis()
        // Check that root view is displayed which verifies rendering has started
        Espresso.onView(isRoot()).check(matches(isDisplayed()))
        val duration = System.currentTimeMillis() - startTime
        
        // Assert that the initial render check took less than 5 seconds (5000 milliseconds)
        assertTrue("Startup check exceeded expected duration: ${duration}ms", duration < 5000)
    }
}
