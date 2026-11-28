# Preparation Task (Section 4.1) – Step-by-Step Solution

_Safety Lab ASI V34: the Acknowledgement Signal Supervising Unit (ASSU) finite state machine._

The solution is not written down anywhere. You derive it from Table 4-2 and Figure 4-2 in the lab sheet itself. This doc gives the method, then both solved tables.

## Where to find what you need

| Need                                             | Where                                                                                                                |
| ------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------- |
| Timing rules (Tim0MIN, Tim1MIN/MAX, Tim2)        | Lab PDF, p. 10, Figure 4-1 and its text                                                                              |
| Events E1 to E6 and actions A0 to A5             | Lab PDF, p. 11, Table 4-1                                                                                            |
| States Z0 to Z5 and transitions T0 to T10        | Lab PDF, p. 11, Figure 4-2 and Table 4-2                                                                             |
| The two signals to solve                         | Lab PDF, p. 12, Figures 4-3 and 4-4                                                                                  |
| Background on the safety monitor and µPLC        | ASI_Safety.pdf, slides 21 to 24 (the monitor's state machine, device control blocks, timers and restart behaviour)   |
| How state machines are read (entry/exit actions) | The UML state machine chapter of your lecture or any UML reference. The lab hints at this with "entry / start Tim0". |

I only skimmed the headings of ASI_Safety.pdf, so these slide numbers are pointers to look at, not confirmed matches for this exact FSM.

## Step by step

**Step 1: Learn the six states.**

- Z0 Blocked: error and power-up state.
- Z1 Released: INP is OFF and Tim0 is still running.
- Z2 Wait for E1: Tim0 is done, waiting for the press.
- Z3 Wait T1min: pressed, Tim1 is running.
- Z4 Wait for E2: pressed long enough, waiting for release.
- Z5 ImpulseGen: OUT = ON.

**Step 2: Write out the transitions as "from → to on event".** Read the arrows in Figure 4-2:

- T1: Z0 → Z1 on E2
- T2: Z1 → Z2 on E3
- T3: Z2 → Z3 on E1
- T4: Z3 → Z4 on E4
- T5: Z4 → Z5 on E2
- T6: Z5 → Z1 on E6 with INP = OFF
- T7: Z5 → Z0 on E6 with INP = ON
- T8: Z1 → Z0 on E1
- T9: Z3 → Z1 on E2
- T10: Z4 → Z0 on E5

**Step 3: Mark the events on the INP curve.** Go through the diagram left to right. Each rising or falling edge of INP is an event (E1 or E2). Each red dashed line where a timer arrow ends is a timer event (E3, E4, E5 or E6).

**Step 4: Start in Z0.** The hatched INP = ON at the left edge means the FSM starts blocked. The first falling edge (E2) takes you to Z1 via T1.

**Step 5: At each event, take the one transition that matches the current state.** Then write the new state and OUT. OUT is ON only in Z5.

**Step 6: Sanity check.** Normal operation must run Z1 → Z2 → Z3 → Z4 → Z5 → Z1. Any detour through Z0 is a timing violation.

## Solution Test1 (Figure 4-3)

| #   | State          | OUT | Why                          |
| --- | -------------- | --- | ---------------------------- |
| 1   | Z1 Released    | OFF | INP fell (T1)                |
| 2   | Z2 Wait for E1 | OFF | Tim0MIN expired (T2)         |
| 3   | Z3 Wait T1min  | OFF | INP rose (T3)                |
| 4   | Z4 Wait for E2 | OFF | Tim1MIN reached (T4)         |
| 5   | Z5 ImpulseGen  | ON  | Released before Tim1MAX (T5) |
| 6   | Z1 Released    | OFF | Tim2 over, INP is OFF (T6)   |

## Solution Test2 (Figure 4-4)

| #   | State          | OUT | Why                                    |
| --- | -------------- | --- | -------------------------------------- |
| 1   | Z1 Released    | OFF | INP fell (T1)                          |
| 2   | Z2 Wait for E1 | OFF | Tim0MIN expired (T2)                   |
| 3   | Z3 Wait T1min  | OFF | INP rose (T3)                          |
| 4   | Z1 Released    | OFF | Released too early (T9), Tim0 restarts |
| 5   | Z0 Blocked     | OFF | Pressed before Tim0 expired (T8)       |
| 6   | Z1 Released    | OFF | INP fell (T1)                          |
| 7   | Z2 Wait for E1 | OFF | Tim0MIN expired (T2)                   |
| 8   | Z3 Wait T1min  | OFF | INP rose (T3)                          |
| 9   | Z4 Wait for E2 | OFF | Tim1MIN reached (T4)                   |
| 10  | Z0 Blocked     | OFF | Held until Tim1MAX expired (T10)       |

OUT stays OFF the whole time in Test2, because the button was never pressed correctly.

## Check before you copy

I read the edge positions off the figures, so compare each row with the dashed lines yourself. Your answers should come from your own reading of the figures. Check these against it, and ask the supervisor if a row looks different to you.
