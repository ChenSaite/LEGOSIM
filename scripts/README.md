# InterChiplet smoke test

Run the test from a Linux checkout with Bash, a C++17 compiler, and the Boost
Filesystem development library. On Ubuntu or Debian, the compiler and library
are available through `sudo apt install g++ libboost-filesystem-dev`.

From the repository root:

```bash
bash scripts/smoke-test.sh
```

Set `CXX` to select a compiler or `BOOST_PREFIX` to use Boost from a separate
installation prefix. The script prints its temporary build and log directory.

The test builds InterChiplet and runs a single round. A mock endpoint reports
42 cycles and a placeholder process completes the network phase. A passing run
ends with `PASS: LEGOSim processed a 42-cycle report.`
