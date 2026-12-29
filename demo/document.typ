// The PDF style, in one document: python pdf/make.py demo/document.typ demo/document.pdf
#import "/pdf/talos.typ": *
#show: talos.with(title: "Alpine flight", subtitle: "Handbook")

#cover("Alpine flight", subtitle: "Handbook", facts: [Version *2.1*], picture: image("chart.jpg", width: 100%),
  note: [Every part of the PDF style of TALOS, in one document.])

#outline(title: [Contents], depth: 2, indent: 1em)

= Joining up

Two aircraft meet over the *ridge* and fly on together. The lead calls the turn, and `wing.join()` does the rest. More in
#link("https://github.com/Sanmopre/talos-style")[the repository]. A term that is new is _set apart_.

- Keep the lead in sight.
- Hold the height within 50 m.

+ Climb to the crossing.
+ Turn when the lead turns.

#table(
  columns: (3cm, 2.4cm, 1fr),
  table.header([Aircraft], [Height], [Task]),
  [Lead], [4 200 m], [Navigates and speaks to the tower],
  [Wing], [4 150 m], [Follows, 30 m to the right],
  [Tanker], [6 000 m], [Waits at the northern beacon],
)

== The order

```python
# joins the lead, 30 m to the right
def join(lead, side="right"):
    return Order(lead, offset=30, side=side)
```

#panel[*Before you fly.* Glass panels keep what belongs together.]
