# Safety Lab ASI V34 – Checklist and How-To

*AS-i Safety at Work, Esslingen University. Based on Safety\_Lab\_ASI\_V34.pdf and the Safety\_Lab.zip project structure. Preparation first, then the lab tasks in order.*

## 0. The big picture (read this first)

- You work in a group of 2, but hand in **one** PDF per group, uploaded to Moodle within **7 days** of the lab date. The PDF is the lab instruction itself (printed and scanned, or filled in on a tablet) plus **23 attached PDF files**.
- Every safety configuration is documented twice, in deliberately different ways (heterogeneous redundancy), because the PC software is not safe:
  - **PATH1**: what you configured in ASiMon (graphic configuration, printed as *\_Text.PDF* and *\_Graphic.PDF*).
  - **PATH2**: what the monitor actually stored, read back as a plain-text log (*\_Config.TXT*, printed to *\_Config.PDF*).
  - You then compare PATH2 against PATH1 by hand and only then **validate**. That comparison is the whole point of the exercise.
- The PLC (CODESYS project Previous.pro) never changes during the lab. Its AS-i master just keeps polling, and it gives you a non-safety diagnostic view.

## 1. Preparation before the lab

### 1.1 Admin checklist

- ☐ Find your partner and agree who keeps the files. Write both names, group and date on the cover page.
- ☐ Decide: printed report (handwrite, scan later) or tablet (annotate the PDF). Print the PDF if you choose paper.
- ☐ Know your university account name (the lab uses it as `<myname>` and as your validation signature).
- ☐ Bring a USB stick. At the end you copy the whole structure to your university drive (Path A) and to the stick (Path B).
- ☐ Download Safety\_Lab.zip and the additional documents from Moodle (SafSecLab / DepSys TIB6, section Safety, Lab Safety).
- ☐ Skim the lecture material on fail-safe systems, AS-i, AS-i Safety at Work, CODESYS and ASiMon. Your zip also contains ASI\_Safety.pdf and Standard\_ASI.pdf, which look like the lecture documents. I have not gone through them in detail.

### 1.2 Folder structure

The inner Safety\_Lab.zip has the project folders at its root, so extract it **into a folder called Safety\_Lab**:

`D:\temp\<myname>\Safety_Lab\`

The result must be:

- `Project00_Backup\` with Previous.pro (provided), Expected\_Content.txt, Your\_Remarks.txt
- `Project01_Default\` with Default.AS3 (provided), Your\_Remarks.txt
- `Project02_NewApp\`, `Project03_AddDev\`, `Project04_EnhApp\`, `Project05_Reload\` (only Your\_Remarks.txt for now; you create the rest)

Use Your\_Remarks.txt in each folder for notes you do not want to forget.

File types: `*.pro` is a CODESYS project, `*.AS3` is an ASiMon project.

### 1.3 Preparation task: the acknowledgement signal FSM (section 4.1)

**What it is.** An acknowledgement push button is a safety signal too, so the monitor supervises it with a small state machine (the ASSU). It has input INP, output OUT and three timers: Tim0, Tim1, Tim2.

**Correct operation (Figure 4-1):**

1. INP must be released (OFF) for at least **Tim0MIN**.
2. Then it is pressed (rising edge E1) and held for at least **Tim1MIN** but not longer than **Tim1MAX**.
3. On release (falling edge E2), OUT goes ON for exactly **Tim2** (a pulse) and the application may start.

**The six states (Figure 4-2):**

| State | Meaning | INP |
| --- | --- | --- |
| Z0 Blocked | Error or power-up state. Nothing happens until the button is released. | ON (or any) |
| Z1 Released | Button released, Tim0 is running (not yet long enough released). | OFF |
| Z2 Wait for E1 | Tim0 expired, waiting for the press. | OFF |
| Z3 Wait T1min | Pressed, Tim1 running, minimum press time not reached yet. | ON |
| Z4 Wait for E2 | Minimum press time reached, waiting for release. | ON |
| Z5 ImpulseGen | OUT = ON while Tim2 runs. | OFF or ON |

**The transitions (Table 4-2), including the one blank in the lab sheet:**

| Transition | From → To | Trigger | Meaning |
| --- | --- | --- | --- |
| T0 | start → Z0 | power-up reset | Always start blocked |
| T1 | Z0 → Z1 | E2 | Button released, A0 starts Tim0 |
| T2 | Z1 → Z2 | E3 | Tim0 expired, A5 stops timers |
| T3 | Z2 → Z3 | E1 | Pressed, A1 starts Tim1 |
| T4 | Z3 → Z4 | E4 | Held long enough, no action |
| T5 | Z4 → Z5 | E2 | Released, A2+A4 start Tim2 and set OUT = ON |
| T6 | Z5 → Z1 | E6 and INP = OFF | Pulse over, A3+A0 set OUT = OFF, start Tim0 |
| T7 | Z5 → Z0 | E6 and INP = ON | Pulse over but button still pressed, A3, blocked |
| T8 | Z1 → Z0 | E1 | Pressed too early (before Tim0 expired), A5, blocked |
| T9 | Z3 → Z1 | E2 | Released too early (before Tim1MIN), A0 |
| T10 | Z4 → Z0 | E5 | Held too long (Tim1MAX), A5, blocked |

The blue transitions are the normal path (T0 to T6). The red ones are timing violations (T7 to T10).

**How to solve Table 4-3.** Walk along the INP curve from left to right. At each edge or timer line (the red dashed vertical lines), ask which event happened and take the matching transition. Write the new state and the value of OUT. OUT is ON only in Z5. Before the first edge, INP is ON (hatched), so the FSM sits in Z0, which is why the table starts at Z1 after the first falling edge.

**Solution, Figure 4-3 (Test1):**

| # | FSM state | OUT |
| --- | --- | --- |
| 1 | Z1: Released | OFF |
| 2 | Z2: Wait for E1 | OFF |
| 3 | Z3: Wait T1min | OFF |
| 4 | Z4: Wait for E2 | OFF |
| 5 | Z5: ImpulseGen | ON |
| 6 | Z1: Released | OFF |

Reason: Tim0MIN passes (T2), press (T3), Tim1MIN reached (T4), release before Tim1MAX (T5, pulse), pulse ends with INP released (T6).

**Solution, Figure 4-4 (Test2):**

| # | FSM state | OUT |
| --- | --- | --- |
| 1 | Z1: Released | OFF |
| 2 | Z2: Wait for E1 | OFF |
| 3 | Z3: Wait T1min | OFF |
| 4 | Z1: Released | OFF |
| 5 | Z0: Blocked | OFF |
| 6 | Z1: Released | OFF |
| 7 | Z2: Wait for E1 | OFF |
| 8 | Z3: Wait T1min | OFF |
| 9 | Z4: Wait for E2 | OFF |
| 10 | Z0: Blocked | OFF |

Reason: Tim0MIN passes (T2), press (T3), released before Tim1MIN (T9, back to Z1). Pressed again while Tim0 is still running (T8, blocked). Released (T1, Z1), Tim0MIN passes (T2), press (T3), Tim1MIN reached (T4), but INP stays on until Tim1MAX expires (T10, blocked). OUT never turns ON.

Please check these against the diagrams yourself before you write them in. I read the edge positions off the figures, and a misread dashed line would shift a row.

### 1.4 Prepare Table 5-1 (addresses)

- Rows 4.1 to 4.4 (Safety Monitor) are pre-filled: addresses 28 to 31, type S, bits D0 to D3. You fill the rest in the lab from the CODESYS device list.
- Columns: description, safe or operational (Saf./Op.), 5-bit AS-i address, device type (S, A or B slave), bit numbers, comment.
- Row 7 (ESPE door switch) is **not connected yet**. You complete it in Task 3.

## 2. Start of the lab day

- ☐ Turn on the 2 **white** switches behind the PC screen (PC and AS-i system power). Do **not** touch the red switches yet.
- ☐ Log in with your university account and open the Moodle course.
- ☐ Create `D:\temp\<myname>\Safety_Lab\` and extract the structure (see 1.2).
- ☐ Now switch on the 2 **red** switches at the AS-i system.
- ☐ Remember: show results to the supervisor several times. If you carry on before showing, keep all files in the right folder with the exact names so the application can be restored.

## 3. Task 1, Project 01: Installation and test (section 5.1)

### 5.1.1 Check the installation

- ☐ Ethernet cable PLC ↔ PC (connection A) and RS232 cable Safety Monitor ↔ PC (connection B) attached as in Figure 3-1. Report anything unusual to the supervisor before doing anything else.
- ☐ The previous application should be running. Test it: pass through the light curtain, and pull out the door latch.

### 5.1.2 CODESYS and PLC

- ☐ Start CoDeSys V2.3 (Windows → Start → 3S Software → CoDeSys V2.3) and pin it to the quick launch bar. Optional: language English.
- ☐ File → Open → `Project00_Backup\Previous.pro`; Project → Rebuild all.
- ☐ Online → Login. If you get the communication error (Figure 5-1), check the Ethernet cable and tell the supervisor.
- ☐ When asked about the direction (Figure 5-2), choose **download from PC to PLC**. Check the direction carefully.
- ☐ Mark the PLC status LEDs in Figure 5-3.
- ☐ Resources → PLC Configuration: compare detected and projected slaves (marked 1 and 2 in Figure 5-4). If they differ, use **Project all** (marked 3).
- ☐ Online → Run. Compare the LEDs with Figure 5-5.

### 5.1.3 Address table

- ☐ In the CODESYS AS-i device list, expand each slave to see its bit field (white = 0, blue = 1).
- ☐ Actuate each device (e.g. press the emergency stop) and watch which address and bit changes. Fill in Table 5-1 (leave the ESPE door switch out for now).
- ☐ Write your **workplace number** on the table and show it to the supervisor.

### 5.1.4 ASiMon start and backup of the previous application

- ☐ Start ASiMon 3 (Windows → Start → Safety at Work → ASiMon 3) and pin it. Cancel the start assistant. Optional: Extras → Language → English.
- ☐ If the monitor is running: Monitor → Stop. The password is given in the lab sheet. **Never change it.**
- ☐ (A) Monitor → Monitor → PC… to upload the current configuration.
- ☐ (B) File → Save as → `Project00_Backup\Previous.AS3`.
- ☐ (C.1) File → Print → Configuration as text → `PATH1_Previous_Text.PDF`. File → Print → Active window as graphic → `PATH1_Previous_Graphic.PDF`.
- ☐ (C.2) Monitor → Configuration log → Request, then Save as → `PATH2_Previous_Config.TXT`.
- ☐ Print that TXT to PDF with a normal PDF printer (one line of text per line of PDF) as `PATH2_Previous_Config.PDF`. **Do not** use ASiMon's own Configuration log → Print PDF, because the sheet says it does not work properly.
- ☐ Read the documents to understand the previous application. You need them again in Task 5.

### 5.1.5 Default safety project

- ☐ File → Open → `Project01_Default\Default.AS3`; Edit → Check configuration (must be correct).
- ☐ (B) Print PATH1: `PATH1_Default_Text.PDF` and `PATH1_Default_Graphic.PDF` into `Project01_Default`.
- ☐ (C) Monitor → PC → Monitor… (download), then teach the code sequences as the dialogue asks (actuate each safety device when requested).
- ☐ (D) Stop the validation dialogue at "Not Validated" (this one time only). Save the log as `PATH2_Default_Config_NonVal.TXT` and print it to `PATH2_Default_Config_NonVal.PDF`.
- ☐ Compare the PATH2 text with the PATH1 documents line by line. If it is correct: Monitor → Validate, signing with your university account name and the password.
- ☐ Save the log again as `PATH2_Default_Config.TXT` and print `PATH2_Default_Config.PDF`.
- ☐ (E) Test of effectiveness: break the light curtain, pull the door latch, press the emergency stop. Default uses **automatic start**, so the OSSDs switch on as soon as all sensors are ON.
- ☐ Mark the monitor LEDs in Figure 5-7 for case 1 (OSSD on) and case 2 (OSSD off, button held pressed). Show the supervisor.

## 4. Task 2, Project 02: New safety application (section 5.2)

Requirement: **one OSSD** that de-energizes via emergency stop, light curtain and mechanical door switch. Use **your** addresses from Table 5-1. The values in the lab figures are samples and not necessarily correct for your workplace.

- ☐ No PLC or slave address changes needed. Just check your addresses.
- ☐ Restart ASiMon. File → New (or New Configuration in the start assistant).
- ☐ Name the application and every component with your workplace number, e.g. `Project_02-WP10_04.12.2024`.
- ☐ Register "Information bus": mark (X) every used slave address, except the monitor's own 28 to 31.
- ☐ Build the logic by drag and drop from the yellow bar: three sensor devices (emergency stop, light curtain, door switch) into one OSSD. The emergency stop must be **dependent**. For the other two, check the type in Figure 5-10. Verify the type matches the real hardware.
- ☐ This application uses **monitored start**, with push button (M) as the acknowledgement. It must follow the timing from section 1.3 above.
- ☐ Edit → Check configuration → "The configuration is correct!"
- ☐ Save as `Project02_NewApp\NewApp.AS3`. Print `PATH1_NewApp_Text.PDF` and `PATH1_NewApp_Graphic.PDF`.
- ☐ Download, teach code sequences, request the log (`PATH2_NewApp_Config.TXT`), print `PATH2_NewApp_Config.PDF`, compare, validate, and save again.
- ☐ Save the project again to NewApp.AS3.
- ☐ Complete Table 5-2 (test of effectiveness): each of the light curtain, door switch and emergency stop must switch the OSSD off.
- ☐ Complete Table 5-3: in CODESYS, Visualizations → Safety. Go through all 8 ON/OFF combinations and note the colour of SYSTEM\_HOLD. This is non-safety diagnostic information, so use it for troubleshooting only. Show the supervisor, save, exit ASiMon.

## 5. Task 3, Project 03: Additional safety device (section 5.3)

- ☐ Copy `Project02_NewApp\NewApp.AS3` to `Project03_AddDev\AddDev.AS3`. Restart ASiMon and open AddDev.AS3.
- ☐ Connect the non-contact sensor to the AS-i line, add it to the CODESYS configuration, and complete the ESPE row of Table 5-1.
- ☐ Add it as safety sensor no. 4 with: name `ESPE Door Switch, WP xx`, type **Dependent**, start-up test **no**, synchronisation time **0.1 s**, no debouncing, local acknowledgement **no**.
- ☐ Work through Table 5-4 and initial each of the 11 steps:
  1. Configuration changed and saved
  2. PATH1 documentation generated
  3. PATH1 validated
  4. Config downloaded to the monitor
  5. Code sequences taught
  6. Configuration log retransferred
  7. PATH2 validated
  8. PATH2 documentation generated
  9. All documents saved to the folder
  10. Test of effectiveness done
  11. Release with the changed application
- ☐ Generate `PATH1_AddDev_Text.PDF`, `PATH1_AddDev_Graphic.PDF`, `PATH2_AddDev_Config.TXT` and `PATH2_AddDev_Config.PDF`. Only the 3 PDFs go into the report. Save, exit, show the supervisor.

## 6. Task 4, Project 04: Enhanced applications (section 5.4)

Copy `Project03_AddDev\AddDev.AS3` to `Project04_EnhApp\EnhApp.AS3`. Restart ASiMon and open it. Each step below is followed by: save, transfer, retransfer, validate.

### 5.4.2 Synchronisation error

- ☐ Select the electromechanical door switch, double-click, set the synchronisation time to **0.1 s**. Save, download, retransfer, validate, start.
- ☐ Pull the door latch out slowly. When the application stops, hold the actuator in position, then push it back. The application should now be **blocked**.
- ☐ Find out how to restart and describe it. Hint to test: a dependent-channel error is normally cleared by bringing **both channels to OFF** (fully opening the switch) and then back ON, followed by the normal start procedure. Verify this on the real system and write what you observed.
- ☐ Change the type to **Forced**, test again, and describe the result. For forced channels, a synchronisation error is treated as fatal. Try to find out how to unlock it (for example, the monitor's own reset or service functions, or a restart). Do not guess: write down what actually worked.
- ☐ Generate the `EnhApp_2.*` set (3 PDFs and 1 TXT) and save the project as `EnhApp_2.AS3`. Exit and restart ASiMon, then open `EnhApp.AS3` again.

### 5.4.3 Start-up test

- ☐ Select the ESPE door switch, double-click, activate **Start-up test**. Save, download, retransfer, validate.
- ☐ Before starting, switch the sensor ON, OFF, ON. Describe what the ASiMon graphical monitor shows.
- ☐ Generate the `EnhApp_3.*` set, save as `EnhApp_3.AS3`, then save again as `EnhApp_4.AS3`.

### 5.4.4 Local acknowledgement

- ☐ In the ESPE door switch menu activate **Local acknowledgement**. Choose type, AS-i address and bit of push button (+) from Table 5-1. Save, download, retransfer, validate.
- ☐ Start the application. It must now need the local acknowledgement first. Describe your result.
- ☐ Generate the `EnhApp_4.*` set (the lab sheet writes it as Project04\_EnhApp\_4.\*) and save `EnhApp_4.AS3`. Exit ASiMon and show the supervisor.

The sheet mentions 12 files named EnhApp\_?.\* and 3 additional project files in this folder. That matches 3 sets of 4 files, plus the project files. Check that your folder looks like that before you leave.

## 7. Task 5, Project 05: Reload previous application (section 5.5)

- ☐ Restart ASiMon. File → Open → `Project00_Backup\Previous.AS3`.
- ☐ Download it again, teach the code sequences, then request the log. Save `Project05_Reload\PATH2_Reload_Config.TXT` and print `PATH2_Reload_Config.PDF`.
- ☐ Validate, comparing carefully against `PATH2_Previous_Config.PDF`. If all is right, release the application.
- ☐ Fill in the validation table (5.5.2) from both PATH2 documents: DOWNLOAD TIME (line 0009) and VALIDATED date, BY, CODE and COUNT (line 0010) for Project00\_Backup and Project05\_Reload.
- ☐ Write the comparison: number of configuration changes, time between the downloads, time between the validations, persons involved, and your comment (think of an investigator after an accident, who would use this log to see who changed the safety configuration, and when).
- ☐ Show the supervisor.

## 8. Final report checklist (section 5.5.3)

- ☐ Zip the whole structure and copy it to your university drive and the USB stick.
- ☐ Write each file's name on its PDF (handwritten or with a PDF editor).
- ☐ **23 PDFs** attached, in this order:
  - Project00\_Backup: PATH1\_Previous\_Text, PATH1\_Previous\_Graphic, PATH2\_Previous\_Config (3)
  - Project01\_Default: PATH1\_Default\_Text, PATH1\_Default\_Graphic, PATH2\_Default\_Config\_NonVal, PATH2\_Default\_Config (4)
  - Project02\_NewApp: PATH1\_NewApp\_Text, PATH1\_NewApp\_Graphic, PATH2\_NewApp\_Config (3)
  - Project03\_AddDev: PATH1\_AddDev\_Text, PATH1\_AddDev\_Graphic, PATH2\_AddDev\_Config (3)
  - Project04\_EnhApp: EnhApp\_2, EnhApp\_3 and EnhApp\_4, each with PATH1 Text, PATH1 Graphic and PATH2 Config (9)
  - Project05\_Reload: PATH2\_Reload\_Config (1)
- ☐ Do **not** attach the PATH2 .TXT files or any .pro or .AS3 files.
- ☐ All handwritten answers filled in: Table 4-3, Figures 5-3, 5-5 and 5-7, Tables 5-1 to 5-4, the descriptions in 5.4.2 to 5.4.4, and the section 5.5.2 table and comment.
- ☐ Merge everything into **one PDF** for the group and upload it to Moodle within 7 days.

## 9. Quick reference: the release recipe

Every time you change the safety configuration, in this order:

1. Edit → Check configuration, then save the .AS3
2. Print PATH1 (Text and Graphic PDFs) and check it against the requirements
3. Stop the monitor, download (PC → Monitor), teach code sequences
4. Request the configuration log and save it as PATH2 .TXT
5. Print the .TXT to PDF with a normal PDF printer
6. Compare PATH2 with PATH1 line by line
7. Validate with your account name, save the log again and print the final PDF
8. Test of effectiveness for every safety device
9. Release
