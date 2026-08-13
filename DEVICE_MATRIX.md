# Device Matrix

The game is configured `LandscapeSensor`. Runtime ScreenGuis use device-safe insets. Simulator results are useful layout evidence but do not replace hardware input, notch, performance, thermal, or TV overscan testing.

| Device / environment | Resolution preset | Evidence executed | Result | Remaining work |
|---|---:|---|---|---|
| Default Studio desktop | Studio viewport | Two Play sessions; 32-test suite twice; local round smoke | PASS for automated/runtime smoke | Mouse shop purchase/equip and 30-minute soak NOT RUN |
| iPhone 17 Pro simulator | 874×402 landscape; runtime viewport observed 749×361 | Lobby and five-tab shop screenshots; panel 737×277 at (6,20); button-size scan | PASS — no panel overflow; no visible button below 44px | Physical notch/home-indicator/touch/thermal NOT RUN |
| Samsung Galaxy A06 simulator | 800×360 landscape; runtime viewport 705×338 | Lobby and five-tab shop screenshots; panel 693×254 at (6,20); button-size scan | PASS — no panel overflow; no visible button below 44px | Low-end hardware frame time, memory, touch, and network NOT RUN |
| iPad Pro M5 13-inch simulator | 1376×1032 landscape; runtime viewport 1375×1031 | Lobby and full browser/detail shop screenshots; panel 980×640; button-size scan | PASS — readable two-pane layout; no visible button below 44px | Physical tablet touch and rotation lock NOT RUN |
| Xbox One simulator | 1920×1080 | Button Y opened shop; GuiService selection became first category; screenshot captured | PARTIAL PASS — open and focus worked | Studio did not reliably switch reported last-input layout; LB/RB, card navigation, preview, purchase/equip, close, overscan, and couch readability require Xbox hardware |
| Notched iPhone hardware | N/A | None | NOT RUN | Required before release sign-off |
| Low-end Android hardware | N/A | None | NOT RUN | Required before release sign-off |
| Tablet hardware | N/A | None | NOT RUN | Required before release sign-off |
| Xbox hardware/TV | N/A | None | NOT RUN | Required before release sign-off |
| VR | Access intended disabled | No join attempt | NOT RUN | Verify VR cannot join in a Limited published test |

## Visual observations

- Prompt, shop, dash, jump, and movement controls did not visibly overlap in the captured phone/tablet scenes.
- Five category tabs were simultaneously visible in compact phone layouts.
- Phone shop cards remained legible and horizontally balanced.
- Tablet shop used the intended browser/detail split.
- Touch-button scans reported no visible `GuiButton` under 44×44 pixels in the open shop.
- Xbox selection highlight was visible, but the screenshot used the 980×640 non-gamepad sizing because Studio retained keyboard/mouse as its last input type. The code’s real gamepad branch targets up to 1180×720 and larger text constraints; this remains unverified on hardware.

## Hardware execution protocol

For each physical device: record model/OS, network, viewport/orientation, graphics quality, average/low frame rate, memory, input method, lobby screenshot, round screenshot, shop screenshot, purchase/equip flow, and Output/client-log anomalies. Use a fresh test profile where economy mutation is required.
