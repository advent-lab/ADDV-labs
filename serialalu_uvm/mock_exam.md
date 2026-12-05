In this mock exam, you will make modifications the serial ALU example provided during Lab 5. This design is a serial ALU that intakes two 2-bit numbers and calculates the sum of the two numbers. The input and output are each sent in/out serially (one bit per clock).

In the environment provided to you, you will see a folder called "exam". Inside it, you will see two folders:

1. Addv-labs: This folder has the sample/template code provided with all the labs during the course, and some more sample code on assertions, coverage and randomization. This folder also has the code for the design/testbench you will work on during this exam (sub-folder `serialalu_uvm`).

2. submit: This is the folder in which you will save the files to be graded (code and report)

This environment has the tools verilator and surfer installed. The Makefile inside the serialalu_uvm folder has the commands for using these tools.

---

Open VS Code (click on the VSCodium icon on the Desktop or type "code ." in the terminal) and look around the code to familiarize yourself with the code inside the sub-folder `serialalu_uvm`. The design and testbench must be familiar to you (hopefully you looked at the code when it was provided during Lab 5). 

Look at the Makefile. You will use the following targets:

make verilator -> To compile and simulate
make surfer -> To see waveforms
make clean -> To remove all temporary files (do not do this unless you absolute have to. compiling from a clean space takes longer)
You need to make the following updates to the design and the verification code:

When you run the simulation by running 'make verilator', you'll see some errors being reported. Make updates to the code to fix them. Assume the DUT is correct, fix the testbench.
The design applies 2-bit inputs and the result is 3-bit. So, ideally you can finish the whole operation (input shifting into the design, addition, and outputs shifting out) in 5 cycles. Currently the design takes longer. Update the design so it takes 5 cycles. Update the testbench accordingly.
Move coverage code from inside the monitor into a separate subscriber component and connect it to the monitor.
Add prints showing what numbers are being injected to the DUT, what the expected result is, and what the observed result is. All values printed should be in decimal. This should use uvm_info.
Copy your updated code (with the Makefile) into the "submit" folder in the environment.

---

Now use Libre Office to create a file/report. The icon for this tool is available on the Desktop of the environment.

#1

Briefly describe the behavior of the updated design using a table that shows what happens from cycle 1 to cycle 7 after reset is deasserted and input is applied by asserting the input enable: When do the bits of the inputs go in, which bits go in when, when do the bits of the outputs come out, which bits come out when, when can the next input be applied. (5 points)

| Cycle |	Behavior |
|   -   |      -     |
|   1   |	   ?     |
|   2   |	   ?     |
|   3   |	   ?     |
|   4   |	   ?     |
|   5   |	   ?     |
|   6   |	   ?     |
|   7   |	   ?     |




#2

Briefly describe the behavior of the updated testbench. Create a table with 3 rows and provide 1-2 line explanation for the following in each row: How does the checking happen, how does the stimulus get randomized, how is the coverage collected. (5 points)

|      -   | Explanation |
|      -   |   -  |
| Checking |	? |
| Stimulus |	? |
| Coverage |	? |




#3

Provide the following screenshots. To take a screenshot, click on the red icon next to Applications on the top left. 

Show the code changes you made that fixed the errors. 
Show the changes you made so the design completes the operation in 5 cycles. Show corresponding changes in testbench as well.
Show the new coverage code inside a subscriber class.
Show the terminal output that has the prints you added.

Save this report (in PDF format) in the "submit" folder in the environment.

---

Extra credit (5 additional points):

Update the design to reverse the order in which inputs and outputs are shifted in/out. Currently the design is based on MSB (most significant bit) first. Update the testbench accordingly.

Then, provide screenshots of the changes you made to reverse the order of inputs/outputs being shifted in/out (both in design and in the testbench code). Clearly add a heading in the report called "Extra Credit".
