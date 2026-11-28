# AI Fortune Teller

iOS SwiftUI lab: animated magic ball, Gemini API integration and four languages
(English, Français, Español, العربية).

## Run

Open the folder in Xcode and run on an iOS simulator or device. Copy
`GeminiConfig.xcconfig.example` to `GeminiConfig.xcconfig`, set
`GEMINI_API_KEY` to your own key, and select that file as the project's
configuration. The key can also be supplied through the `GEMINI_API_KEY`
environment variable. No key is committed.

## Verification

    python3 scripts/validate_fortune.py

The script checks each lab-sheet requirement against the Swift source
(14/14 PASS). The submission host is Linux without Xcode/SwiftUI, so iOS
compilation and simulator screenshots could not be produced there; the report
states this limitation explicitly.

Individual report: [AI_Fortune_Teller_Report.pdf](AI_Fortune_Teller_Report.pdf)
