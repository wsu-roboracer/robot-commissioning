# 0001. Use shell/python scripting for automated provisioning

**Status:** Accepted
**Date:** 2026-09-28
**Deciders:** Eve Jensen, Samuel Swank

## Context

We need to automatically provision the robot to reduce manual labor and human
error.

Constraints:
- Must work with Nvidia Jetson Orin Nano, Nvidia JetPack 6, Ubuntu 22.04, and
  ROS2 Humble Hawkbill.
- Must be idempotent.
- Students and instructors should be able to use easily without in-depth
  knowledge.
- The Orin and ROS2 must interact with physical hardware.

## Options considered

### Option A: Manual scripts

Setup is handled by shell and python scripts.

- Pro: Familiarity, most students will be at least somewhat familiar with
  python and bash.
- Pro: Flexible, we control the whole process. If another solution is chosen
  in the future, the scripts will still prove useful.
- Pro: No dependencies, you can just clone the repo and run.
- Con: We handle idempotency. There's no built-in solution for idempotency, so
  we have to handle that ourselves.
- Con: Shell scripting in particular has poor error handling and is easy to
  mess up.

### Option B: Ansible

- Pro: Idempotent by design, so we don't have to handle that.
- Pro: Already well-designed for provisioning Linux machines.
- Con: A new tool to learn, both for us and for future students.
- Con: Likely requires us writing our own modules, which means we still have
  to handle some idempotency and error handling.

### Option C: Docker

- Pro: Great reproducibility, the same docker image should run the same
  despite the underlying OS.
- Pro: Setup is easy, since it just requires pulling and running the docker
  image.
- Con: Extra difficulty interfacing with robot hardware
- Con: Some steps would be difficult or impossible to handle inside a docker
  container. For example, the RealSense camera requires changing the kernel,
  which we cannot do in a container.

### Option D: Pre-built disk image

- Pro: Once image is created, all the configuration is as easy as flashing the
  board.
- Con: Difficult to update the image.
- Con: Can't update an existing robot.

## Decision

We chose **Option A**.

The primary reason is flexibility. We are able to design and write the scripts
to work for our specific use case, and others will be able to adapt our
scripts for their own needs. If, in the future, a new solution is decided on,
our scripts will still prove useful.

The other upsides of the other options do not outweigh the downsides. With
every other option, will require a lot of wrangling to make the tool fit our
needs.

## Consequences

**Easier now:**
- We can begin writing scripts, without learning new tools.
- Writing the scripts as individual pieces that can be glued together later.

**Harder now:**
- Idempotency and error handling, since we have to do it ourselves.

**We are committed to:**
- Writing the error handling and idempotency logic ourselves.

**We should revisit this if:**
- Idempotency and error handling become a problem.
