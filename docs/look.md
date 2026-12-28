# The look

A dark, calm room with a map in the middle. The view fills the whole window, and everything else is glass that lies on it.

## Colours and what they mean

| Colour | Use it for | Not for |
|---|---|---|
| Amber `--amber` | What is switched on, the one main button of a dialog, focus, the value of a slider | Decoration, or text to read |
| Cyan `--cyan` | What the system tells: news, readings, headings of tables | What can be pressed |
| White `--ink`, `--soft` | Text. Soft for names of values and notes, full white for the values | |
| Blue, red, neutral | Whose it is: friend, rival, nobody. As a small bar, a point or a name | States such as good and bad |
| Red `--danger`, `--trouble`, `--alarm` | What is broken: `--danger` for a message over the view, `--trouble` behind white text, `--alarm` for text on glass | Buttons that remove something |

Never tell something by colour alone: write it too.

## Glass

- Panels are glass: a dark tint, a light sheen from the top left, a bright upper rim, a soft shadow, and the view behind it blurred
  and darkened. White text stays readable, also over snow.
- Panels keep 14 px from each other and from the edge, and have corners of 20 px. Dialogs have 26 px.
- Do not put glass on glass. Inside a panel, group with space or a thin `--line`, and put fields on `--well`.
- The blur needs a graphics card. Without one, switch to the plain look, which is a nearly solid panel (`.plain`, or `plain` on TalosGlass).

## Text

- Manrope, 14 px. Weight 500 for text, 600 for buttons, 700 for titles and values.
- Notes are 12 px and soft. Titles of dialogs are 18 px.
- Titles and values have a slight white glow. Text in a paragraph does not.
- Numbers that change use figures of equal width, so that they do not jump.
- Sentence case, short words: "Join up", not "JOIN UP" or "Execute formation".

## Controls

- Buttons are pills, fields have corners of 10 px, and both are 30 px high.
- One amber button in a dialog, on the right. What cancels is quiet, to its left.
- A choice out of two to five is a row of segments. A longer one is a list to choose from.
- On and off is a switch.
- What opens fades in within 0.2 s. Nothing moves when the person has asked their computer for less motion.
