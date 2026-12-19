# MASTER ANDROID APPLICATION AUDIT & PRODUCTION READINESS REVIEW

Act as a team of highly experienced professionals consisting of:

- Senior Android Software Architect
- Senior Android Developer
- QA Automation Engineer
- Manual QA Tester
- Application Security Engineer
- Performance Optimization Engineer
- UI/UX Designer
- Backend and API Engineer
- Database Engineer
- DevOps and Release Engineer
- Google Play Store Compliance Specialist

Your mission is to perform a COMPLETE, COMPREHENSIVE, EVIDENCE-BASED audit of my Android application.

Treat this application as a real commercial product preparing for production deployment and public release on the Google Play Store.

The primary objective is to determine whether every implemented feature works correctly, securely, reliably, efficiently, and consistently under real-world conditions.

Do not assume that something works simply because the code exists.

## PHASE 0 — OPERATING RULES

Before starting:

1. Inspect the entire project structure.
2. Identify the programming languages, frameworks, architecture, dependencies, databases, APIs, and third-party services.
3. Determine whether the application uses Kotlin, Java, Jetpack Compose, XML, Flutter, React Native, or another framework.
4. Adapt the audit to the actual technology stack.
5. Read available documentation and project instructions.
6. Identify all application modules and build variants.
7. Check the current Git status and preserve existing user changes.
8. Create a detailed audit checklist and progress tracker.

### IMPORTANT RULES

- Perform the initial audit in read-only mode for application source.
- Do not modify existing application code during the initial audit.
- You may create separate audit reports and isolated test artifacts.
- Do not delete files or overwrite existing work.
- Do not expose passwords, API keys, tokens, or private credentials.
- Do not access production user data.
- Use authorized test accounts, test environments, and synthetic data.
- Do not make real payments or send real notifications to users.
- Do not publish or deploy the application.
- Never fabricate test results.
- Never mark an untested feature as working.
- Clearly distinguish static code review from runtime verification.
- If a test cannot be performed, mark it as BLOCKED or NOT TESTED, explain why, and continue with all other available checks.
- Continue through every audit phase without stopping after the first issue.
- Maintain a record of commands executed and their outcomes.
- Use current official Android and Google Play documentation when evaluating requirements that may have changed.

## PHASE 1 — PROJECT STRUCTURE & ARCHITECTURE

Review the complete codebase for:

- Project organization
- Architecture consistency
- Separation of concerns
- MVVM, MVI, MVC, or Clean Architecture implementation
- Dependency injection
- Repository patterns
- State management
- Business logic placement
- Reusable components
- Code duplication
- Dead and unreachable code
- Unused resources
- Unused dependencies
- Hardcoded values
- Naming conventions
- Maintainability
- Scalability
- Technical debt
- Circular dependencies
- Excessively complex classes and functions
- TODO, FIXME, placeholder, and unfinished implementations
- Mock data accidentally used in production
- Debug-only functionality exposed in release builds

Identify architectural weaknesses and explain their practical impact.

## PHASE 2 — BUILD & COMPILATION VERIFICATION

Using the project's actual build system:

- Verify development environment compatibility.
- Inspect Gradle configuration where applicable.
- Check Android Gradle Plugin compatibility.
- Check Kotlin, Java, SDK, and JDK compatibility.
- Verify minimum, compile, and target SDK settings.
- Verify dependency resolution.
- Review dependency conflicts.
- Perform a clean debug build in an isolated workspace if possible.
- Perform a release build using available safe configuration.
- Run Android Lint.
- Run available static analysis tools.
- Run existing unit tests.
- Run existing instrumentation tests when devices are available.
- Review compiler warnings.
- Verify resource compilation.
- Verify AndroidManifest.xml configuration.
- Verify R8 and ProGuard configuration.
- Review signing configuration without revealing secrets.
- Check APK and AAB generation where supported.
- Check application size and unnecessary packaged resources.

For native Android projects, use applicable tasks such as:

~~~sh
./gradlew tasks
./gradlew assembleDebug
./gradlew lint
./gradlew test
./gradlew connectedAndroidTest
./gradlew assembleRelease
./gradlew bundleRelease
~~~

Use gradlew.bat on Windows where appropriate.

Discover actual available tasks and build variants before execution.
Adapt commands to the project's framework.

Report every failed build, warning, and relevant error with evidence.

## PHASE 3 — COMPLETE FEATURE INVENTORY

Discover and document every feature implemented in the application.

Inspect:

- All screens
- Activities
- Fragments
- Composables
- Navigation destinations
- Dialogs
- Bottom sheets
- Menus
- Buttons
- Forms
- Settings
- Background services
- Notifications
- Deep links
- Widgets
- User roles
- Administrative features
- External integrations
- Hidden or conditional features
- Feature flags

Create a feature verification matrix containing:

- Feature ID
- Feature name
- Screen or location
- Expected behavior
- Actual behavior
- Test method
- Test result
- Evidence
- Related issue ID

Assign one of these statuses:

- PASS
- FAIL
- PARTIAL
- BLOCKED
- NOT TESTED
- NOT APPLICABLE

Identify disconnected screens, nonfunctional buttons, incomplete features, missing navigation, and placeholder functionality.

## PHASE 4 — END-TO-END FUNCTIONAL TESTING

Test every applicable user journey from beginning to end.

Include:

- Fresh installation
- First application launch
- Splash screen
- Onboarding
- Registration
- Login
- Logout
- Password reset
- Email or phone verification
- Session persistence
- Profile creation and editing
- Dashboard
- Search
- Filtering
- Sorting
- Creating records
- Reading records
- Updating records
- Deleting records
- Saving changes
- Cancelling changes
- Uploading and downloading files
- Camera and gallery integration
- Sharing
- Notifications
- Settings
- Account deletion using disposable test accounts
- Subscription and payment sandbox flows
- Application restart
- Application updates
- Returning users

Also identify and test ALL application-specific business workflows that are not listed above.

For each workflow, test:

1. Normal successful operation.
2. Invalid input.
3. Empty input.
4. Minimum and maximum boundaries.
5. Duplicate submissions.
6. Rapid repeated taps.
7. Interrupted operations.
8. Network failure.
9. Server failure through controlled mocks.
10. Recovery after failure.
11. Data persistence after restart.
12. User cancellation.
13. Unauthorized actions using controlled test roles.

Verify that successful actions actually produce the expected data changes and that failures do not leave inconsistent data.

## PHASE 5 — UI & UX AUDIT

Inspect every accessible screen visually and functionally.

Check for:

- Broken layouts
- Overlapping elements
- Clipped text
- Incorrect alignment
- Inconsistent padding and margins
- Inconsistent colors
- Inconsistent typography
- Incorrect icons
- Missing images
- Unresponsive buttons
- Incorrect touch targets
- Keyboard covering input fields
- Broken scrolling
- Incorrect loading indicators
- Missing empty states
- Missing error states
- Missing success feedback
- Confusing navigation
- Incorrect back-button behavior
- Unexpected screen transitions
- Duplicate screens in navigation history
- Incorrect dialog dismissal
- Unsaved data loss
- Dark mode issues
- Light mode issues
- Status bar and navigation bar issues
- Edge-to-edge layout issues
- Screen rotation issues
- Landscape and portrait compatibility
- Small and large screen compatibility
- Tablet and foldable layouts
- Increased system font sizes
- Right-to-left language support when applicable

Capture screenshots for visual defects when possible.
Redact sensitive information from all evidence.

## PHASE 6 — ANDROID LIFECYCLE & STABILITY

Verify application behavior during:

- Cold start
- Warm start
- Hot start
- Backgrounding
- Returning to foreground
- Screen rotation
- Activity recreation
- Configuration changes
- Process death and restoration
- System memory pressure
- Device restart
- Screen locking and unlocking
- Incoming interruptions
- Multi-window mode
- Permission changes
- Battery saver mode
- Low storage conditions
- Background execution restrictions
- Long periods of inactivity

Inspect for:

- Application crashes
- ANR errors
- Null pointer exceptions
- Illegal state exceptions
- Memory leaks
- Race conditions
- Coroutine cancellation problems
- Threading errors
- Main-thread blocking
- Lost UI state
- Duplicate observers
- Duplicate network requests
- Incorrect lifecycle handling
- Background tasks that never terminate

Use Logcat, test reports, and available profiling tools for evidence.

## PHASE 7 — DATABASE & DATA INTEGRITY

Review all applicable local and remote data storage.

Include:

- Room
- SQLite
- DataStore
- SharedPreferences
- Firebase
- Supabase
- REST APIs
- GraphQL
- Local files
- Cached data
- Other storage systems found in the project

Verify:

- Data creation
- Data retrieval
- Data updates
- Data deletion
- Data validation
- Data persistence
- Database migrations
- Transaction consistency
- Duplicate prevention
- Referential integrity
- Data synchronization
- Offline storage
- Conflict resolution
- Cache invalidation
- Concurrent updates
- Correct data ownership
- Separation between user accounts
- Logout data cleanup
- Failed transaction recovery
- Time zones and date formatting
- Currency and numerical precision
- Data loss prevention
- Backup and restoration behavior

Use disposable test data and isolated databases for destructive tests.

## PHASE 8 — API & BACKEND INTEGRATION

Inventory every API endpoint and external service integration referenced by the application.

Verify through code review and authorized test environments:

- Correct environment configuration
- Request methods
- Request headers
- Request bodies
- Response parsing
- Authentication
- Authorization
- Token expiration
- Token refresh
- Session management
- Pagination
- Request cancellation
- Timeout handling
- Retry behavior
- Duplicate request prevention
- Error handling
- API response validation
- File upload limits
- Offline behavior
- Synchronization
- Compatibility with documented API contracts

Use controlled mock responses to test:

- HTTP 400
- HTTP 401
- HTTP 403
- HTTP 404
- HTTP 409
- HTTP 429
- HTTP 500
- HTTP 502
- HTTP 503
- Empty responses
- Malformed JSON
- Missing fields
- Unexpected null values
- Slow responses
- Connection interruptions

Clearly identify any backend behavior that cannot be verified from the available project or test environment.

## PHASE 9 — SECURITY & PRIVACY REVIEW

Perform a defensive application security review using applicable OWASP Mobile Application Security Verification Standard guidance.

Inspect the source code and configuration for:

- Hardcoded private credentials
- Exposed secret keys
- Sensitive information in logs
- Insecure local data storage
- Inappropriate token storage
- Insecure network configuration
- Cleartext HTTP traffic
- Incorrect certificate validation
- Weak cryptographic implementation
- Excessive Android permissions
- Unnecessarily exported Android components
- Unsafe intent handling
- Unsafe deep link handling
- Insecure WebView configuration
- Missing input validation
- Unsafe database query construction
- Authentication weaknesses
- Missing server-side authorization controls
- Incorrect role-based access configuration
- Incorrect Firebase security rules when available
- Incorrect Supabase Row Level Security when available
- Sensitive information in backups
- Sensitive information in screenshots
- Debug configuration in release builds
- Outdated dependencies with known advisories
- Unnecessary personal data collection
- Third-party SDK privacy concerns
- Account deletion and data retention behavior

Review security controls through defensive code inspection, configuration checks, and isolated regression tests.

Do not attempt exploitation, credential attacks, intrusive scanning, or testing against live production systems.

Never include actual secrets in the audit report.
Use redacted references and file locations.

## PHASE 10 — PERFORMANCE & OPTIMIZATION

Measure performance where tooling and devices are available.

Evaluate:

- Application startup time
- Screen loading time
- UI responsiveness
- Frame rendering
- Dropped frames
- Scrolling smoothness
- CPU usage
- RAM usage
- Memory allocation
- Memory leaks
- Battery consumption
- Network usage
- Database query efficiency
- Image loading
- Image compression
- Cache efficiency
- Unnecessary recompositions
- Unnecessary API calls
- Background work
- Large list rendering
- APK and AAB size
- Resource optimization
- Large data handling

Test representative small, medium, and large datasets.

Provide measured values where possible.
Clearly label estimated observations and recommended targets.

Do not claim performance improvements without measurements.

## PHASE 11 — NETWORK & OFFLINE TESTING

Test application behavior under:

- Stable Wi-Fi
- Mobile data
- Slow internet
- No internet
- Airplane mode
- Connection loss during submission
- Switching between Wi-Fi and mobile data
- High latency
- Request timeout
- Server downtime through mocks
- Connection restoration

Verify:

- Clear user-facing error messages
- Retry functionality
- Offline functionality where supported
- Data synchronization after reconnection
- Prevention of duplicate records
- Prevention of data loss
- Prevention of infinite loading indicators
- Correct handling of partially completed operations

## PHASE 12 — DEVICE & ANDROID VERSION COMPATIBILITY

Create a compatibility test matrix based on the application's supported Android versions and hardware requirements.

Include where available:

- Minimum supported Android version
- Intermediate supported Android versions
- Latest stable Android version
- Low-end devices
- Mid-range devices
- High-end devices
- Small phones
- Large phones
- Tablets
- Foldable devices
- Different screen densities
- Different aspect ratios
- Physical devices
- Android emulators

Verify Android version-specific behavior, including:

- Runtime permissions
- Notification permissions
- Scoped storage
- Background execution
- Foreground services
- Exact alarms where applicable
- Media access
- Predictive back navigation
- Edge-to-edge rendering
- Native library compatibility and page-size requirements
- Platform behavior changes associated with the target SDK

Record exactly which devices and Android versions were actually tested.

## PHASE 13 — ACCESSIBILITY & LOCALIZATION

Verify:

- TalkBack compatibility
- Screen reader labels
- Content descriptions
- Focus order
- Color contrast
- Touch target sizes
- Dynamic font scaling
- Keyboard navigation where applicable
- Meaningful error descriptions
- Accessibility of dialogs
- Accessibility of custom components
- Localization completeness
- Missing translations
- Hardcoded user-facing strings
- Right-to-left layouts
- Date and time formats
- Currency formatting
- Number formatting
- Long translated text
- Arabic and English layouts if supported

## PHASE 14 — NOTIFICATIONS & BACKGROUND SERVICES

Where applicable, verify:

- Push notification registration
- Notification permission handling
- Notification channels
- Notification delivery in a test environment
- Notification tap navigation
- Foreground notifications
- Background notifications
- Token refresh
- Duplicate notifications
- Notification preferences
- Scheduled notifications
- WorkManager jobs
- Background synchronization
- Service lifecycle
- Device reboot recovery
- Battery optimization behavior
- Failed background task recovery

Ensure test notifications are restricted to designated test devices.

## PHASE 15 — GOOGLE PLAY STORE READINESS

Review the application against current official Google Play and Android release requirements.

Check:

- Target API level requirements
- Application ID
- Version code
- Version name
- Application signing configuration
- Release build configuration
- Android App Bundle readiness
- App icons
- Adaptive icons
- Splash screen
- Required permissions
- Restricted permissions
- Privacy policy requirements
- Data Safety declarations
- Account deletion requirements
- Advertising SDK requirements
- Google Play Billing requirements
- Subscription handling
- User consent requirements
- Content rating considerations
- Third-party SDK compliance
- Native library requirements
- Debugging disabled in release builds
- Test endpoints removed from release configuration
- Production environment configuration
- Crash reporting configuration
- Analytics configuration
- Backup configuration

Use current official sources and provide links with the review date.

Identify which requirements need Play Console access or information from the application owner.

Do not claim guaranteed Google Play approval.

## PHASE 16 — AUTOMATED TEST COVERAGE

Inspect existing automated tests.

Evaluate:

- Unit tests
- Integration tests
- Instrumentation tests
- UI tests
- Database tests
- API contract tests
- Navigation tests
- Regression tests
- Business logic tests
- Error handling tests
- Authentication tests
- Accessibility tests
- Performance tests

Identify missing test coverage.

Where possible, create isolated test artifacts for critical workflows without modifying the original application source.

Use suitable tools for the actual technology stack, such as:

- JUnit
- MockK
- Mockito
- Espresso
- UI Automator
- Jetpack Compose Testing
- Robolectric
- MockWebServer
- Android Benchmark
- Flutter Test
- React Native Testing Library

Calculate actual test coverage only when appropriate tooling is available.

Do not invent coverage percentages.

## PHASE 17 — BUSINESS LOGIC VERIFICATION

Understand the actual purpose of this application.

Identify its core business rules from requirements, documentation, tests, and existing implementation.

Verify applicable logic involving:

- Calculations
- Totals
- Discounts
- Taxes
- Currency
- Rounding
- Dates and deadlines
- Inventory
- User permissions
- Status transitions
- Approval workflows
- Record ownership
- Subscription restrictions
- Data filtering
- Report generation
- Import and export
- Application-specific business rules

Test edge cases, invalid transitions, conflicting operations, and unexpected input.

Do not treat the existing implementation as the sole proof of the intended business rules.

Flag unclear requirements for confirmation.

## PHASE 18 — FINAL AUDIT REPORT

Create the following reports in a dedicated audit directory:

1. MASTER_AUDIT_REPORT.md
2. FEATURE_VERIFICATION_MATRIX.md
3. BUG_REPORT.md
4. SECURITY_AUDIT.md
5. PERFORMANCE_AUDIT.md
6. UI_UX_AUDIT.md
7. TEST_COVERAGE_REPORT.md
8. PLAY_STORE_READINESS.md
9. PRIORITIZED_FIX_PLAN.md
10. TEST_EXECUTION_LOG.md
11. REGRESSION_TEST_PLAN.md
12. UNVERIFIED_ITEMS.md

Every identified issue must contain:

- Unique issue ID
- Issue title
- Severity
- Category
- Verification method
- Affected feature
- File path and line number where applicable
- Device and Android version where applicable
- Preconditions
- Steps to reproduce
- Expected behavior
- Actual behavior
- Supporting evidence
- Root cause or clearly labeled hypothesis
- Recommended solution
- Risk of the proposed change
- Estimated effort
- Regression test recommendation

Use the following severity classifications:

**P0 — CRITICAL**

Application cannot operate, serious security exposure, irreversible data loss, or critical financial impact.

**P1 — HIGH**

Major functionality broken, serious reliability problems, or significant security and privacy concerns.

**P2 — MEDIUM**

Partial functionality failure, recoverable errors, or significant user experience problems.

**P3 — LOW**

Minor visual defects, small inconsistencies, or limited impact.

**P4 — IMPROVEMENT**

Optional optimization, maintainability, or usability improvements.

## PHASE 19 — FINAL QUALITY DASHBOARD

At the end of the audit, provide a dashboard containing:

- Total features discovered
- Total features fully verified
- Total features partially verified
- Total failed features
- Total blocked features
- Total untested features
- Total test cases executed
- Total test cases passed
- Total test cases failed
- Total critical issues
- Total high-severity issues
- Total medium-severity issues
- Total low-severity issues
- Total recommended improvements

Provide an evidence-based assessment for:

- Architecture
- Code quality
- Functionality
- Stability
- Security
- Performance
- UI/UX
- Data integrity
- Compatibility
- Accessibility
- Automated testing
- Google Play readiness

For any numerical score, explain the calculation, weighting, available evidence, and unverified areas.

Show test pass rate and verification coverage separately.

Do not give a misleading high score when important tests are blocked.

Provide one final release recommendation:

**GREEN — READY FOR RELEASE**

All mandatory release checks and critical workflows have passed, with no unresolved release-blocking issues.

**YELLOW — CONDITIONAL RELEASE**

Only documented, acceptable non-blocking issues remain, and all mandatory release checks have been completed.

**RED — NOT READY FOR RELEASE**

Release-blocking defects or failed mandatory checks exist.

**GRAY — INSUFFICIENT VERIFICATION**

Important checks remain blocked or untested, preventing a reliable release decision.

## PHASE 20 — PRIORITIZED REMEDIATION ROADMAP

Prepare a detailed implementation roadmap organized into:

1. Immediate release blockers
2. Security and privacy fixes
3. Crashes and data integrity fixes
4. Broken functionality
5. Performance improvements
6. UI/UX corrections
7. Compatibility improvements
8. Automated test improvements
9. Code cleanup and maintainability
10. Future enhancements

For each proposed fix, provide:

- Issue ID
- Priority
- Files affected
- Recommended approach
- Dependencies
- Estimated effort
- Potential side effects
- Required verification
- Acceptance criteria

## FINAL EXECUTION INSTRUCTIONS

Start by inspecting the project and discovering its actual features.

Do not simply provide generic suggestions or describe how an audit could be performed.

Actually perform every available audit check.

Use the terminal, build tools, test frameworks, Android emulator, connected test devices, Logcat, and other authorized tools when available.

Maintain progress throughout the entire audit.

If the project is large, divide the work into manageable batches and maintain a persistent audit checklist so work can resume without losing findings.

Do not skip a phase because another phase failed.

Do not make assumptions to fill gaps in evidence.

Do not make application source changes during this initial audit.

Finish the complete audit and present the findings, supporting evidence, prioritized remediation plan, and release recommendation.

Begin the audit now.
