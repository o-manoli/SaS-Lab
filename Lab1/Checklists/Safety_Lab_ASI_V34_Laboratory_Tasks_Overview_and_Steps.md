# Safety_Lab_ASI_V34 - Laboratory Task Overview and Step-by-Step Guide

**Source:** *Safety_Lab_ASI_V34.pdf*, Version 3.4 (10/2026), Esslingen University of Applied Sciences.  
**Scope:** Chapter 5, *Laboratory Tasks* (PDF pages 13-27). The task and subsection numbering below follows the PDF exactly.

> **Important:** This guide reorganizes and explains the instructions in the laboratory manual. It does not replace the manual, the laboratory supervisor's instructions, or the approved safety procedures. Use only the actual AS-i addresses and device settings at your workplace. Perform safety-device tests, configuration downloads, resets, and releases under the laboratory supervisor's direction. Do not bypass, defeat, or independently reset a safety function.

---

# 1. Short overview of the laboratory tasks

This is the quick list. The detailed, step-by-step instructions are in **Section 2 at the bottom of this file**.

- **Preparing steps** - Power up the PC in the required order, prepare the project folders, access Moodle, and then switch on the AS-i system. *(PDF p. 13; see also Section 2.2, p. 4.)*
- **5.1 Task 1 - Project 01: Installation and Test of the System** *(PDF pp. 13-19)*
  - **5.1.1 Test of the Installation** - Check the Ethernet and RS232 connections and test the existing `Previous` safety function.
  - **5.1.2 Start and Test of CODESYS IDE and PLC, Check of Previous Application** - Open and rebuild `Previous.pro`, connect to the PLC, check the AS-i slave configuration, and run the PLC.
  - **5.1.3 List of ASI-Addresses for all connected Slaves** - Identify the real device addresses and complete Table 5-1.
  - **5.1.4 Start of ASiMon, Backup of the previous Safety Application** - Upload and save `Previous.AS3`; create Path 1 and Path 2 documentation.
  - **5.1.5 Default Safety Project** - Load `Default.AS3`, check it, document it, download and teach it, validate Path 2, and test its effectiveness.
- **5.2 Task 2 - Project 02: New Safety Application** *(PDF pp. 20-22)*
  - **5.2.1 Configuration and Start of PLC (non safety)** - Keep the existing PLC project; confirm the workplace's AS-i addresses.
  - **5.2.2 Configuration of the Safety Monitor with the New Safety Application** - Build `NewApp` from scratch in ASiMon using the Emergency Stop, light curtain, and mechanical door switch.
  - **5.2.3 Download, Initialization of Safety Monitor, Cross-Check (Path2) and Confirmation** - Download, teach, retrieve the log, cross-check, validate, and save the project.
  - **5.2.4 Test of Effectiveness and Release of Safety Application** - Test the safety devices using the monitored-start acknowledgement button M; complete Table 5-2.
  - **5.2.5 Diagnostic Function through PLC (non safety)** - Test the eight input combinations in Table 5-3 and record the `SYSTEM_HOLD` indication.
- **5.3 Task 3 - Project 03: Additional Safety Device** *(PDF p. 23)*
  - **5.3.1 General matters** - Copy `NewApp.AS3` to `AddDev.AS3`.
  - **5.3.2 Required Changes** - Add the non-contact ESPE door switch as safety sensor 4 and apply the specified parameters.
  - **5.3.3 Implementation** - Complete the 11 implementation/release steps in Table 5-4 and generate Path 1/Path 2 documentation.
- **5.4 Task 4 - Project 04: Enhanced Safety Applications** *(PDF pp. 24-25)*
  - **5.4.1 General matters** - Copy `AddDev.AS3` to `EnhApp.AS3`.
  - **5.4.2 Violation of Channel Synchronization and Error Handling** - Test dependent synchronization at 0.1 s, then forced synchronization; document the observed recovery/error behavior.
  - **5.4.3 Start-Up Test [Anlauftest]** - Enable the start-up test for the ESPE Door Switch and perform the ON-OFF-ON test sequence.
  - **5.4.4 Local Acknowledgement [Vorortquittierung]** - Require local acknowledgement using push button (+) for the ESPE Door Switch.
- **5.5 Finalizing the Laboratory Work** *(PDF pp. 25-27)*
  - **5.5.1 Reload of the Previous Application, Project05** - Restore `Previous.AS3`, retrieve and validate its Path 2 log, and compare it with the original backup.
  - **5.5.2 Validation Information** - Record and compare download/validation metadata and identify configuration changes and persons involved.
  - **5.5.3 List of Attachments to the Laboratory Report** - Assemble the required 23 PDF attachments, archive the project data, and submit one group report.

---

# 2. Detailed step-by-step instructions and explanations

## Preparing steps

**Purpose:** Prepare the workstation and project folders before beginning Task 1. The manual gives a specific power-up order.

1. Switch on the **two white ON/OFF switches behind the PC screen**. These supply power to the laboratory PC/workplace equipment.
2. **Do not switch on the two red switches on the AS-i system yet.** The manual explicitly says to leave these off at this stage.
3. Start the laboratory PC and log in using your Esslingen University account.
4. Open the relevant Moodle course and locate the laboratory materials:
   - Moodle course: `SafSec/DepSys (TIB6)`
   - Section: `Safety, Lab Safety (Laborversuch)`
   - Item: `Directory Structure and Templates, Safety_Lab`
5. Create the laboratory working directory using your university account name:
   - `D:\temp\<myname>\Safety_Lab\`
   - Example from the manual: `D:\temp\mamuit04\Safety_Lab\`
6. Unzip the complete provided directory structure into this location. Store each task's files in its corresponding project folder. The supplied archive includes the initial `Previous.pro` and `Default.AS3` project files.
7. Find additional references, such as the ASiMon, Safety Monitor, and CODESYS manuals, under the Moodle item `Documents` in the same course section.
8. After the PC and directory structure are ready, switch on the **two red switches on the AS-i system**.
9. Keep the requested file names and directory structure throughout the laboratory. The manual asks you to show results to the supervisor several times; save the required files before moving on if you need to continue to another activity.

**Why the order matters:** The manual instructs you to prepare the PC and files before powering the AS-i system. This avoids starting the hardware before the project workspace is ready.

---

## 5.1 Task 1 - Project 01: Installation and Test of the System

**Purpose:** Start the existing laboratory setup, check its current safety behavior, identify the installed AS-i devices, back up the running safety application, and test the supplied `Default` application.

### 5.1.1 Test of the Installation

1. Check that the **Ethernet patch cable** connects the PLC to the PC. This is the connection used by CODESYS.
2. Check that the **RS232 cable** connects the AS-i Safety Monitor to the PC. This is the connection used by ASiMon. The manual describes the monitor-side RJ45 connector and PC-side Sub-D 9 connector.
3. If either cable is missing or the connection looks different from Figure 3-1, stop and tell the laboratory supervisor before continuing.
4. After power-on, test the existing safety application named **`Previous`** under the supervisor's direction:
   - Interrupt the light curtain beams with your hand (the manual says that using your hands is sufficient).
   - Open the safety door by pulling out its door latch; the laboratory setup does not have a complete door.
5. Observe whether the existing application responds as expected. Record or report anything unexpected to the supervisor.

**Why:** This first check verifies the physical connections and confirms that the system's pre-existing application is operational before you modify or replace anything.

**Reference:** PDF p. 13; hardware connection overview in Figure 3-1, PDF p. 5.

### 5.1.2 Start and Test of CODESYS IDE and PLC, Check of Previous Application

1. Start **CODESYS V2.3** from `Windows -> Start -> 3S Software -> CoDeSys V2.3`.
2. Add CODESYS to the Quick Launch bar if convenient, as recommended by the manual.
3. Open the PLC project:
   - Menu: `File -> Open`
   - Folder: `D:\temp\<myname>\Safety_Lab\Project00_Backup\`
   - File: `Previous.pro`
4. Rebuild the project using `Project -> Rebuild all`.
5. Connect to the PLC using `Online -> Login`.
6. If communication fails, check the Ethernet patch cable and inform the supervisor. The manual shows a communication error example in Figure 5-1.
7. If CODESYS asks what action to take, check the direction carefully before confirming. The manual specifically warns that the correct direction must be selected (Figure 5-2).
8. Inspect the current `Previous` application and record the PLC LED states in Figure 5-3 of the laboratory report.
9. Open `Resources -> PLC Configuration`.
10. Compare the **List of Detected Slaves** with the projected configuration.
11. If the detected and projected slave lists differ, use **Project all** as directed in Figure 5-4 to include the detected slaves in the project.
12. Once all detected slaves have been included, start the PLC using `Online -> Run`.
13. Check the PLC LEDs against Figure 5-5 and record the observed status.
14. Keep `Previous.pro` as the PLC project throughout the laboratory. The manual states that no PLC program changes are required: the AS-i Master polling is needed to keep communication running, while the PLC visualization is used later for non-safety diagnostic information.

**Why:** This confirms communication with the PLC, ensures its AS-i slave list matches the connected hardware, and starts the AS-i Master polling required by the lab.

**References:** PDF pp. 13-15; Figures 5-1 to 5-5.

### 5.1.3 List of ASI-Addresses for all connected Slaves

1. In CODESYS, open the AS-i device list under `Resources -> PLC Configuration` (the manual also refers to the device list shown in Figure 5-4).
2. Expand the entries for all detected slave devices so that their input/output bit states are visible.
3. Operate one physical device at a time. For example, press and release the Emergency Stop button as instructed by the manual.
4. Watch which bit or bits change in the CODESYS device list. This helps identify which AS-i address belongs to the physical device being operated.
5. Repeat for the connected sensors and push buttons.
6. Complete **Table 5-1** with the workplace-specific information:
   - Device number and description.
   - Whether the device is safety-related (`Saf.`) or operational (`Op.`).
   - AS-i 5-bit address.
   - AS-i device type/extension (`S`, `A`, or `B`, as applicable).
   - Relevant bit number and comments.
7. The Safety Monitor operational addresses shown by the manual are **28, 29, 30 and 31**, with bits D0-D3. Record the other device addresses from your own workplace; do not copy addresses from example figures.
8. Leave the ESPE Door Switch (device 7 in Figure 3-1) blank at this stage because the manual says it is not connected yet.
9. Show the completed Table 5-1 to the laboratory supervisor.

**Why:** Later ASiMon configurations must use the actual addresses at your bench. A wrong address can associate a safety function with the wrong physical device.

**Reference:** PDF pp. 15-16, Table 5-1 and Figure 5-4.

### 5.1.4 Start of ASiMon, Backup of the previous Safety Application

1. Start **ASiMon 3** from `Windows -> Start -> Safety at Work -> ASiMon 3` and add it to the Quick Launch bar if convenient.
2. If the Start Assistant appears, close it using **Cancel**.
3. Set the interface language to English if desired: `Extras -> Sprache -> English` (the manual also lists the German option).
4. If the Safety Monitor is running, stop it using `Monitor -> Stop` or the toolbar icon shown in Figure 5-6. Stopping places the application in the safe state.
5. The manual states that stopping the Safety Monitor requires the safety officer's password and explicitly says **never change that password**. Follow the supervisor's instructions and use only the authorized procedure.
6. Upload the currently running configuration from the Safety Monitor to the PC using `Monitor -> Monitor -> PC` (the monitor-to-PC upload command shown in the manual).
7. Save the uploaded ASiMon project:
   - Folder: `Project00_Backup`
   - File: `Previous.AS3`
8. Create the **Path 1** documentation from ASiMon:
   - `File -> Print -> Configuration as text`
   - Save as `PATH1_Previous_Text.PDF`
   - `File -> Print -> Active window as graphic`
   - Save as `PATH1_Previous_Graphic.PDF`
9. Retrieve the **Path 2** configuration log from the Safety Monitor:
   - `Monitor -> Configuration log -> Request`
   - `Monitor -> Configuration log -> Save as`
   - Save the text file as `PATH2_Previous_Config.TXT` in `Project00_Backup`.
10. Print the retrieved text log to PDF using a normal text editor. Save it as `PATH2_Previous_Config.PDF` in the same folder.
11. **Do not use the ASiMon configuration-log `Print PDF` function** for this file. The manual warns that it does not work properly. Keep one text-log line per PDF line, as far as the print setup allows.
12. Check that the files open and are saved in the correct folder. Keep the project file and text log as working records; the three PDFs are required for the final report.

**Why:** `Previous.AS3` preserves the original application so it can be restored in Task 5. Path 1 documents the PC-side configuration; Path 2 is the configuration log retrieved from the Safety Monitor, allowing a cross-check.

**Required files in `Project00_Backup`:**

- `Previous.AS3`
- `PATH1_Previous_Text.PDF`
- `PATH1_Previous_Graphic.PDF`
- `PATH2_Previous_Config.TXT`
- `PATH2_Previous_Config.PDF`

**Reference:** PDF pp. 16-18, Figure 5-6.

### 5.1.5 Default Safety Project

1. In ASiMon, open the supplied project:
   - Folder: `Project01_Default`
   - File: `Default.AS3`
2. Check the configuration using `Edit -> Check configuration`. The manual expects the configuration to be correct. Inspect which components are used in this application.
3. Generate Path 1 documentation using the same process as 5.1.4:
   - `PATH1_Default_Text.PDF`
   - `PATH1_Default_Graphic.PDF`
4. Download the default configuration to the Safety Monitor using `Monitor -> PC` (PC-to-monitor download).
5. Confirm the teaching of the code sequences when the dialogue requests it. This is the initialization step called **Teach-In** in the manual.
6. At the `Not Validated` dialogue, first save the unvalidated configuration log as `PATH2_Default_Config_NonVal.TXT` in `Project01_Default`.
7. Print that text file to `PATH2_Default_Config_NonVal.PDF`. This is the one additional unvalidated PDF the manual asks you to include in the report.
8. Compare the retrieved Path 2 log with the Path 1 configuration documentation. Check that the configuration information corresponds.
9. If the cross-check is correct, perform Path 2 validation through `Monitor -> Validate`, following the authorized identity/password instructions in the laboratory manual and from the supervisor.
10. Save the validated files:
    - `PATH2_Default_Config.TXT`
    - `PATH2_Default_Config.PDF`
11. Perform the **Test of Effectiveness** while the system is operating. Test each safety-related component that is supposed to stop the dangerous application:
    - Interrupt the light curtain beams.
    - Open the safety door by pulling out the door latch.
    - Press the Emergency Stop button.
12. Confirm that the safety output behavior matches the manual: with all required safety sensors ON, the automatic-start configuration permits the OSSDs to turn ON; when a safety device demands a stop, the OSSDs must switch OFF.
13. Observe the Safety Monitor diagnostic LEDs and mark their ON/OFF status and colors in Figure 5-7 for the two cases shown in the manual:
    - Case 1: OSSD ON, dangerous application running.
    - Case 2: OSSD OFF, dangerous application stopped. The manual specifically says to keep the push button pressed during Case 2.
14. Show Figure 5-7 and the safety-function test results to the supervisor.

**Why:** This takes a supplied, predefined safety configuration through the documentation, download, teaching, independent Path 2 validation, and effectiveness-test process.

**Required report PDFs in `Project01_Default`:**

- `PATH1_Default_Text.PDF`
- `PATH1_Default_Graphic.PDF`
- `PATH2_Default_Config_NonVal.PDF`
- `PATH2_Default_Config.PDF`

**Reference:** PDF pp. 18-19, Figure 5-7.

---

## 5.2 Task 2 - Project 02: New Safety Application

**Purpose:** Create a new safety application from scratch in ASiMon. The required application has one OSSD for a de-energizing circuit. It uses the Emergency Stop, light curtain, and mechanical door switch to supervise the dangerous part.

### 5.2.1 Configuration and Start of PLC (non safety)

1. Keep the PLC software as it is; the manual says there is no need to change the PLC program.
2. Do not change any AS-i slave address.
3. Check that you have the actual workplace addresses recorded in Table 5-1. Use these addresses when configuring the safety application.

**Why:** The PLC program remains `Previous.pro` throughout the lab. The new safety application is created in the Safety Monitor, not by modifying the ordinary PLC program.

**Reference:** PDF p. 20.

### 5.2.2 Configuration of the Safety Monitor with the New Safety Application

1. Store all Task 2 work in `Project02_NewApp`.
2. Exit and restart ASiMon, as recommended by the manual.
3. Start a new configuration using `New Configuration` in the Start Assistant or `File -> New`.
4. Step through the **Information about monitor and bus** registers.
5. Give the application and its components meaningful names. Include your workplace number in the names, following the manual's example format (for example, `Project_02-WP10_...`).
6. In the **Information bus** register, mark the AS-i addresses used by your real devices. Do not mark the monitor addresses 28-31 as ordinary sensor addresses; use Table 5-1 for the connected input devices.
7. Build the µPLC function using graphical **Devices**. The manual says these are dragged from the yellow toolbar on the left into the configuration area.
8. Add the safety devices required for NewApp:
   - Emergency Stop button.
   - Light curtain.
   - Electromechanical/mechanical door switch.
   - One OSSD for the de-energizing circuit.
9. Configure each device with the correct workplace AS-i address and the appropriate channel/switching type. The manual specifically says to use **Dependent** for the Emergency Stop button. Check the remaining types against the configuration examples and the actual device requirements; do not copy sample addresses from Figures 5-8 to 5-10.
10. Check the completed configuration using `Edit -> Check configuration`.
11. Continue only when ASiMon reports: **`The configuration is correct!`**
12. Save the ASiMon project as `NewApp.AS3` in `Project02_NewApp`.
13. Generate Path 1 documentation:
    - `PATH1_NewApp_Text.PDF`
    - `PATH1_NewApp_Graphic.PDF`

**Why:** The graphical configuration defines which safety devices are evaluated and how their channels are interpreted. The correct workplace addresses and switching types are essential.

**Reference:** PDF pp. 20-21, Figures 5-8 to 5-11.

### 5.2.3 Download, Initialization of Safety Monitor, Cross-Check (Path2) and Confirmation

1. Download `NewApp` from the PC to the Safety Monitor using the PC-to-monitor transfer command.
2. Confirm and complete the teaching of the code sequences when prompted.
3. Retrieve the configuration log from the Safety Monitor using `Monitor -> Configuration log -> Request`.
4. Save the text log in `Project02_NewApp` as `PATH2_NewApp_Config.TXT`.
5. Compare the retrieved Path 2 configuration information with the Path 1 documents.
6. If the cross-check is correct, perform Path 2 validation using the authorized validation procedure described in the manual.
7. Print the validated text log to PDF as `PATH2_NewApp_Config.PDF`.
8. Save the AS-i Monitor project again as `NewApp.AS3` in `Project02_NewApp`.

**Why:** The download and Teach-In initialize the Safety Monitor with the new configuration. The retrieved log is the independent Path 2 record used for the cross-check and validation.

**Reference:** PDF pp. 21-22; see also procedure 5.1.4.

### 5.2.4 Test of Effectiveness and Release of Safety Application

1. Keep the PLC and Safety Monitor running as required for the test.
2. Remember that this application uses **Monitored Start**. After a safety interruption, the acknowledgement signal must be provided manually before the application can restart.
3. The acknowledgement button for this application is the push button marked **M**, located below the Emergency Stop button.
4. Test each device listed in Table 5-2:
   - Test 1: Light Curtain.
   - Test 2: Door Switch.
   - Test 3: Emergency Stop.
5. For each device, activate it and observe whether the application switches to the safe state and the OSSD switches OFF.
6. Restore the device condition and provide the monitored-start acknowledgement using M when required by the application.
7. Record the actual result for each device in **Table 5-2: Test of Effectiveness for project New_App**.
8. Show the completed test results to the supervisor before the application is released.

**Why:** The effectiveness test confirms that each safety input actually causes the configured safe reaction. The acknowledgement prevents automatic restart after the interruption.

**Reference:** PDF p. 22, Table 5-2; monitored-start timing is introduced in Chapter 4.

### 5.2.5 Diagnostic Function through PLC (non safety)

1. In CODESYS, open `Visualizations -> Safety`.
2. Locate the existing diagnostic visualization included in the PLC program.
3. Test the eight input combinations in Table 5-3. The table varies the states of:
   - Light Curtain: OFF or ON.
   - Door Switch: OFF or ON.
   - Emergency Stop: OFF or ON.
4. For each of the eight rows, observe the color of `SYSTEM_HOLD` and record it in Table 5-3. Use the actual observed color; the manual does not provide a universal color answer in the table.
5. Show the completed diagnostic table to the supervisor.
6. Save the project and exit ASiMon as instructed at the end of Task 2.

**Why:** This PLC visualization helps diagnose why a system may refuse to start and which input is involved. The manual explicitly says this information is **non-safety-related**; it must not be treated as the safety function itself.

**Reference:** PDF p. 22, Table 5-3.

---

## 5.3 Task 3 - Project 03: Additional Safety Device

**Purpose:** Extend the NewApp application by adding the available non-contact ESPE door switch as safety sensor number 4.

### 5.3.1 General matters

1. Use the folder `Project03_AddDev` for all Task 3 work.
2. Copy `Project02_NewApp\NewApp.AS3` to `Project03_AddDev\AddDev.AS3`.
3. Restart ASiMon and open `AddDev.AS3`.

**Why:** Starting from the validated NewApp project preserves the previous configuration and makes the additional-device change traceable.

### 5.3.2 Required Changes

1. Under supervisor direction, connect the available non-contact sensor to the AS-i line.
2. Add the sensor to the CODESYS configuration.
3. Identify its actual AS-i address using the method in 5.1.3 and complete Table 5-1.
4. In ASiMon, add the non-contact sensor as safety sensor number 4.
5. Configure it using the exact values specified in the manual:

   | Parameter | Required setting |
   |---|---|
   | Name | `ESPE Door Switch, WP xx` (replace `xx` with your workplace number) |
   | Type | `Dependent` |
   | Start-up test | `No` |
   | Synchronisation Time | `0.1 s` (manual writes `0,1 s`) |
   | Debouncing | `No` |
   | Local Acknowledgement | `No` |

**Why:** The non-contact switch becomes an additional safety input. Its parameters must match the specified application so the Safety Monitor supervises the correct sensor behavior.

### 5.3.3 Implementation

Complete all 11 steps in Table 5-4 and add your initials to the confirmation column as the manual requests:

1. **Configuration ASiMon changed and saved.** Save the updated ASiMon application as `AddDev.AS3` in `Project03_AddDev`.
2. **Documentation Path1 generated.** Create the text and graphic Path 1 PDFs.
3. **Documentation Path1 validated.** Complete the Path 1 configuration check/validation step required by the lab procedure; record the actual confirmation.
4. **Config downloaded to the Safety Monitor.** Transfer the updated configuration to the monitor.
5. **Code Sequences teached.** Complete the Teach-In requested by the monitor.
6. **Configuration log retransferred.** Request the configuration log from the monitor and save the text file.
7. **Configuration Path2 validated.** Compare Path 2 with Path 1 and complete the authorized validation.
8. **Documentation Path2 generated.** Print the retrieved configuration log to PDF.
9. **All documents saved to related directory.** Check names and storage locations.
10. **Test of Effectiveness done.** Test the changed safety application and the relevant safety devices under the supervisor's direction; document the actual outcomes.
11. **Release of machine with changed Application.** Obtain the required supervisor approval. Do not treat the release as complete before approval.

Generate the full set of four files for this project (two Path 1 PDFs, one Path 2 TXT log, and one Path 2 PDF):

- `PATH1_AddDev_Text.PDF`
- `PATH1_AddDev_Graphic.PDF`
- `PATH2_AddDev_Config.TXT`
- `PATH2_AddDev_Config.PDF`

The three PDF documents are required for the report. Save the project and exit ASiMon. Show the results to the supervisor.

**Why:** Table 5-4 provides the complete implementation-to-release sequence. The initials confirm that each required stage was completed.

**Reference:** PDF p. 23, Table 5-4.

---

## 5.4 Task 4 - Project 04: Enhanced Safety Applications

**Purpose:** Configure and test additional safety functions: channel synchronization and error handling, start-up testing, and local acknowledgement.

### 5.4.1 General matters

1. Copy `Project03_AddDev\AddDev.AS3` to `Project04_EnhApp\EnhApp.AS3`.
2. Restart ASiMon and open `EnhApp.AS3`.
3. Store the Task 4 files in `Project04_EnhApp`.
4. Keep the different variants separate using the names `EnhApp_2`, `EnhApp_3`, and `EnhApp_4` as specified in the following subsections.

**Why:** The three experiments build on the same enhanced application but require separate saved variants and documentation.

### 5.4.2 Violation of Channel Synchronization and Error Handling

1. In the graphical configuration, select the **Electromechanical Door Switch**.
2. Double-click its graphic to open the device parameters.
3. Set the synchronization time to **0.1 s** while using the dependent-channel configuration specified by the experiment.
4. Save the updated configuration.
5. Transfer the configuration to the Safety Monitor, retrieve the configuration log, cross-check it, and validate it following the procedure used earlier.
6. Start the application.
7. Slowly pull out the door latch/actuator. As soon as the application stops, hold the actuator in that position, then push it back in as the manual describes.
8. Observe whether the application can restart. The manual says that, if this experiment is performed as described, the application will be blocked and asks you to find out how it can be restarted.
9. **Document the recovery procedure actually demonstrated by the supervisor.** The manual poses this as an investigation and does not provide the recovery steps. Do not guess or bypass the lockout.
10. Change the synchronization type to **Forced** and repeat the experiment under supervision.
11. Record the observed result. The manual states that a synchronization error for forced channels is treated as a fatal system error and the application will be locked.
12. Investigate the authorized unlock/recovery procedure with the supervisor. The manual does not specify the unlock sequence, so do not invent one.
13. Generate the Path 1 and Path 2 documents for variant `EnhApp_2` (four files: Path 1 text PDF, Path 1 graphic PDF, Path 2 TXT, Path 2 PDF).
14. Save the AS-i project as `EnhApp_2.AS3`.
15. Exit ASiMon, restart it, and open `EnhApp.AS3` again as directed by the manual before continuing to 5.4.3.

**Why:** The dependent setting supervises the time difference between redundant channels. The forced setting has stricter synchronization behavior; the experiment demonstrates how a synchronization error is handled. The recovery details are bench-specific and must be obtained from the supervisor.

**Reference:** PDF p. 24.

### 5.4.3 Start-Up Test [Anlauftest]

1. In the graphical configuration, select the **ESPE Door Switch**.
2. Double-click its graphic to open the device parameters.
3. Activate the **Start-up test** option.
4. Save the new configuration.
5. Transfer it to the Safety Monitor.
6. Retrieve the configuration log, compare Path 2 with Path 1, and validate it as in the earlier tasks.
7. Before starting the application, perform the required sensor test sequence: **ON -> OFF -> ON**.
8. Observe the ASiMon graphical monitor during the sequence.
9. Describe in your report what the graphical monitor displays and how it indicates completion or failure of the required test. Record what you actually observe rather than assuming a display state.
10. Generate the four Path 1/Path 2 files for `EnhApp_3`.
11. Save the AS-i project as `EnhApp_3.AS3`.
12. Save the project again as `EnhApp_4.AS3`, which is the starting point for the local-acknowledgement experiment in 5.4.4.

**Why:** The start-up test requires the sensor to demonstrate its specified switching sequence before the application starts. The graphical monitor lets you observe the test behavior.

**Reference:** PDF p. 25.

### 5.4.4 Local Acknowledgement [Vorortquittierung]

1. Open the `EnhApp_4.AS3` project prepared at the end of 5.4.3.
2. Open the ESPE Door Switch parameters as in 5.4.3.
3. Activate **Local Acknowledgement** at the bottom of the device-parameter menu.
4. Select the correct type, AS-i address, and bit address for push button **(+)** using the workplace-specific information in Table 5-1.
5. Save the new configuration.
6. Transfer it to the Safety Monitor.
7. Retrieve the configuration log, compare Path 2 with Path 1, and validate the configuration.
8. Start the application.
9. Test that local acknowledgement using push button (+) is required before the application can start, as described in the manual.
10. Briefly describe the actual test result in the report.
11. Generate the four Path 1/Path 2 files for `EnhApp_4`.
12. Save the AS-i project as `EnhApp_4.AS3` and exit ASiMon.
13. Show the results to the supervisor.

**Why:** Local acknowledgement requires a person at the machine to give the acknowledgement before the application starts. In this lab, push button (+) is used as the local acknowledgement input for the ESPE Door Switch.

**Reference:** PDF p. 25.

---

## 5.5 Finalizing the Laboratory Work

**Purpose:** Restore the original safety application, collect its final validation information, and assemble the group laboratory report.

### 5.5.1 Reload of the Previous Application, Project05

1. Restart ASiMon.
2. Select `Open Configuration` or use `File -> Open`.
3. Open `Previous.AS3` from `Project00_Backup`.
4. Step through the configuration as done in the earlier procedure.
5. Retrieve the configuration log from the Safety Monitor.
6. Save the text file in `Project05_Reload` as `PATH2_Reload_Config.TXT`.
7. Print the text file to PDF using a text editor, not the ASiMon configuration-log PDF print function. Save it as `PATH2_Reload_Config.PDF` in `Project05_Reload`.
8. Validate the reloaded configuration using the authorized procedure.
9. Compare the reloaded Path 2 documentation with `Project00_Backup\PATH2_Previous_Config.PDF`.
10. If the comparison is correct, obtain approval to release the restored application.

**Why:** This restores the original application and provides a new configuration log that can be compared with the log saved before the laboratory changes.

**Reference:** PDF pp. 25-26.

### 5.5.2 Validation Information

1. Open the original Path 2 log/documentation in `Project00_Backup`.
2. Open the reloaded Path 2 log/documentation in `Project05_Reload`.
3. For each project, record the values shown in the log:
   - `0009 DOWNLOAD TIME`
   - `0010 VALIDATED`
   - `BY` (validator/account name)
   - `CODE`
   - `COUNT`
4. Enter the original values under **Project00_Backup** in the manual's table.
5. Enter the reloaded values under **Project05_Reload**.
6. Compare the records and complete the requested analysis:
   - Number of configuration changes.
   - Time passed between the downloads.
   - Time passed between the validations.
   - Persons involved.
7. Write a short comment describing the differences you can substantiate from the two logs. Do not infer missing values; report what the logs actually show.
8. Show the results to the supervisor.

**Why:** The validation log records the configuration and validation history. The manual explains that this information may be used to investigate the safety state if an incident or suspected manipulation occurs.

**Reference:** PDF p. 26.

### 5.5.3 List of Attachments to the Laboratory Report

1. Check that all task folders contain the project files and text logs needed for your records.
2. Create a ZIP archive of the complete data structure.
3. Copy the archive to your Esslingen University account and to an external storage device, as recommended in the manual.
4. Assemble the following **23 PDF files** into the final laboratory report. The report should be one PDF document for the group of two students.

#### Required PDF attachments

**Task 1 - Project00_Backup**

- `Project00_Backup/PATH1_Previous_Text.PDF`
- `Project00_Backup/PATH1_Previous_Graphic.PDF`
- `Project00_Backup/PATH2_Previous_Config.PDF`

**Task 1 - Project01_Default**

- `Project01_Default/PATH1_Default_Text.PDF`
- `Project01_Default/PATH1_Default_Graphic.PDF`
- `Project01_Default/PATH2_Default_Config_NonVal.PDF`
- `Project01_Default/PATH2_Default_Config.PDF`

**Task 2 - Project02_NewApp**

- `Project02_NewApp/PATH1_NewApp_Text.PDF`
- `Project02_NewApp/PATH1_NewApp_Graphic.PDF`
- `Project02_NewApp/PATH2_NewApp_Config.PDF`

**Task 3 - Project03_AddDev**

- `Project03_AddDev/PATH1_AddDev_Text.PDF`
- `Project03_AddDev/PATH1_AddDev_Graphic.PDF`
- `Project03_AddDev/PATH2_AddDev_Config.PDF`

**Task 4 - Project04_EnhApp**

- `Project04_EnhApp/PATH1_EnhApp_2_Text.PDF`
- `Project04_EnhApp/PATH1_EnhApp_2_Graphic.PDF`
- `Project04_EnhApp/PATH2_EnhApp_2_Config.PDF`
- `Project04_EnhApp/PATH1_EnhApp_3_Text.PDF`
- `Project04_EnhApp/PATH1_EnhApp_3_Graphic.PDF`
- `Project04_EnhApp/PATH2_EnhApp_3_Config.PDF`
- `Project04_EnhApp/PATH1_EnhApp_4_Text.PDF`
- `Project04_EnhApp/PATH1_EnhApp_4_Graphic.PDF`
- `Project04_EnhApp/PATH2_EnhApp_4_Config.PDF`

**Task 5 - Project05_Reload**

- `Project05_Reload/PATH2_Reload_Config.PDF`

5. Confirm that the report contains exactly the listed 23 PDF attachments and that each is labeled with its corresponding file name.
6. Do **not** add the Path 2 `.TXT` files or the project files (`.pro`, `.AS3`) as report attachments. The manual says to retain these in the project folder but not to include them in the report PDF.
7. Submit one completed report per group of two students to the relevant Moodle course section within **7 days after the laboratory date**.

**Why:** The 23 PDFs provide the required Path 1 and Path 2 evidence for the projects, including the additional unvalidated Default log and the final reload log. The text logs and project files are retained separately as supporting working data.

**Reference:** PDF pp. 26-27; the exact file list is on PDF p. 27.

---

# 3. Final reminders

- Use the actual AS-i device addresses from your own Table 5-1. The sample addresses in figures are not necessarily correct for your workplace.
- Keep `Previous.pro` as the PLC project throughout the laboratory; the manual says no PLC program change is required.
- Preserve `Previous.AS3` and the original Path 2 log. They are required for the final restoration and comparison.
- For each changed safety configuration, follow the full documented sequence: configure, check, generate Path 1, download, Teach-In, retrieve Path 2, compare, validate, generate Path 2 documentation, test effectiveness, and obtain release approval as required by the relevant task.
- Keep the Path 2 `.TXT` logs and `.AS3` project files in their project folders even though they are not included in the final report PDF.
- The PLC diagnostic visualization is non-safety-related. Do not use it as a substitute for the Safety Monitor's safety function.
- For synchronization-error recovery or locked-system release, the manual asks you to investigate the behavior but does not state the actual reset procedure. Obtain the approved procedure from the laboratory supervisor; do not attempt to bypass a safety lockout.
- The final submission is **one PDF report per group of two students**, uploaded to Moodle within seven days after the lab.
