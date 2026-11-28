"""Static verification of the iOS SwiftUI lab on a host without Xcode.

Checks the source against each requirement in the lab sheet. This does not
compile iOS code; the report states that limitation explicitly.
"""

from pathlib import Path
import re
import sys

ROOT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent / "repos" / "AI_Fortune_Teller"
checks = []


def check(name: str, files: list[str], patterns: list[str]) -> None:
    text = "\n".join((ROOT / f).read_text(errors="replace") for f in files)
    ok = all(re.search(pattern, text, re.IGNORECASE) for pattern in patterns)
    checks.append((name, ok, "PASS" if ok else "FAIL"))


check("app entry point @main WindowGroup", ["AI_Fortune_TellerApp.swift"],
      [r"@main", r"WindowGroup", r"ContentView\(\)"])
check("dark purple gradient background", ["ContentView.swift"],
      [r"LinearGradient", r"startPoint", r"\.black"])
check("magic ball with radial gradient", ["ContentView.swift"],
      [r"Circle\(\)", r"RadialGradient", r"frame\(width: 240"])
check("animated pulse, shadow and sparkle", ["ContentView.swift"],
      [r"\.scaleEffect", r"\.animation", r"repeatForever", r"\.shadow", r"sparkles"])
check("prediction text with opacity+scale transition", ["ContentView.swift"],
      [r"\.transition\(\.opacity\.combined\(with: \.scale\)\)", r"Text\(fortune\)"])
check("empty text before first prediction", ["ContentView.swift"], [r'Text\(""\)'])
check("four horizontal language choices", ["ContentView.swift"],
      [r"ScrollView\(\.horizontal", r"English", r"Français", r"Español", r"العربية"])
check("magic gradient button with wand icon", ["ContentView.swift"],
      [r"Predict My Future", r"wand\.and\.stars", r"RoundedRectangle", r"\[\.pink, \.purple, \.blue\]"])
check("required @State properties", ["ContentView.swift"],
      [r"@State private var fortune", r"@State private var isLoading",
       r"@State private var selectedLanguage"])
check("async Gemini call with URLSession", ["AIService.swift"],
      [r"func getFortune\(language:", r"async throws", r"URLSession\.shared\.data"])
check("Codable response model", ["AIService.swift"],
      [r"struct GeminiResponse: Codable", r"generateContent"])
check("language-specific funny prompt", ["AIService.swift"],
      [r"funny fortune teller", r"short, absurd, funny prediction", r"language\.promptName"])
check("key externalized, not hardcoded", ["AIService.swift", "GeminiConfig.xcconfig.example"],
      [r"GEMINI_API_KEY", r"YOUR_GEMINI_API_KEY"])

# Negative cases: no API key literal may be committed.
all_text = "\n".join(p.read_text(errors="replace") for p in ROOT.glob("*.swift"))
no_key = re.search(r"AIza[0-9A-Za-z_-]{20,}", all_text) is None
checks.append(("no Gemini key literal in source", no_key, "PASS" if no_key else "FAIL"))

for name, _, status in checks:
    print(f"{status}: {name}")
failed = sum(1 for _, ok, _ in checks if not ok)
print(f"{len(checks) - failed}/{len(checks)} checks passed")
sys.exit(1 if failed else 0)
