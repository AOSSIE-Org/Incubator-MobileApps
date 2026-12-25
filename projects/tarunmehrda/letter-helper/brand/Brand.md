# Brand

## Logo
`logo.svg`: a letter with a check mark. The user, not the app, has the last word on what a letter says. The Android icons use the same drawing.

`letter-scene.svg`: the letter in its envelope, for the empty home screen.

`aossie-logo.svg` belongs to AOSSIE and is used unchanged.

## Colors

| Name | Value | Use |
|---|---|---|
| Teal | `#0B6E6E` | Main color, buttons, icon background |
| Deep teal | `#074C4C` | The envelope flap, labels on photos |
| Amber | `#F2A541` | What needs attention: the scan button, values to check, letters due soon |
| White | `#FFFFFF` | The letter in the logo |

All other colors, in light and dark mode, are derived from teal by Material 3. The code reads these values from `lib/ui/theme.dart`.

## Shapes
The app looks like post: the teal panels are the back of an envelope with its flap, and due dates are pages of a tear-off calendar.

## Typography
The phone's own font, in the Material 3 text styles. It covers Hindi, follows the user's text size and adds nothing to the app's size.
