# Third-Party Notices and Attribution

## Asynchronous FIFO RTL reference

- Project: [dpretet/async_fifo](https://github.com/dpretet/async_fifo)
- Maintainer: Damien Pretet (dpretet) and upstream contributors
- License: MIT, as stated in the upstream [LICENSE](https://github.com/dpretet/async_fifo/blob/master/LICENSE) and RTL source headers.

The core dual-clock FIFO architecture, Gray-coded pointers, pointer synchronization, and full/empty flag logic were developed with reference to this project. Any reused or adapted upstream code remains subject to its original license and copyright notices. No claim of exclusive authorship of the referenced architecture or upstream RTL is made.

For any redistributed upstream code, retain the original notices in the affected files and include a copy of the LICENSE from the upstream revision actually used. The upstream revision used during development has not yet been recorded. A transcription of the LICENSE visible on the upstream GitHub master branch is included at [licenses/dpretet-async_fifo-LICENSE.txt](licenses/dpretet-async_fifo-LICENSE.txt) (consulted December 9, 2026). The raw file was not available for byte-for-byte verification. The displayed license does not contain a separate copyright-holder line; no such line has been invented. This reference copy does not establish a match with the development revision. Preserve any copyright and license notices in the actual reused source files and verify against the revision used before publication.

## Technical literature

- Clifford E. Cummings, *Simulation and Synthesis Techniques for Asynchronous FIFO Design*, SNUG San Jose, 2002. [Paper (university-hosted copy)](https://twins.ee.nctu.edu.tw/courses/ip_core_04/resource_pdf/cummings1_final.pdf). The upstream FIFO project identifies this paper as a design reference.

Technical literature is cited for its architectural concepts. Third-party figures or paper excerpts are not covered by the repository's MIT license for project-owned code, if adopted. Obtain permission where necessary before reproducing them.

## Project-specific engineering work

This portfolio documents the integration of reset synchronization and safe read/write request gating, directed functional and reset test cases, XDC timing and CDC constraints, Vivado synthesis and implementation, post-route analysis, and Tcl-based flow automation. These are project-specific engineering activities, not claims that every underlying design technique or line of code was invented independently.

## Tool-generated outputs

AMD Vivado and XSim were used for simulation, FPGA implementation and analysis. Generated reports retain their original tool copyright notices. Third-party software, documentation and tool-generated material remain subject to their respective applicable terms.
