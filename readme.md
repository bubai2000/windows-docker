# Windows-on-Docker

Containerized Windows 11 for running the niche applications not available for Linux(Yet!).

## Quick Start

### 1. Installation

Run the included setup script to install dependencies and pull the Windows image(Windows 11 IoT LTSC):

```bash
chmod +x setup.sh
./setup.sh
```

Monitor the installation after setup at [localhost](http://localhost:8006/)

Also, feel free to use your own version of Windows 11 by updating the entries in `setup.sh`. Download links are available at [Massgrave.dev](https://massgrave.dev/genuine-installation-media)

### 2. Launch & Connect

Run the main script to start the container and automatically launch the RDP session once Windows is ready:

```bash
chmod +x run-windows.sh
./run-windows.sh
```

---

## Credits & Acknowledgments

This setup is built upon the incredible work of the following projects:

* **[Dockur/Windows](https://github.com/dockur/windows)** - For maintaining the Docker image that makes Windows-on-Docker possible and performant.
* **[Massgrave.dev](https://massgrave.dev/)** - For providing the Windows ISOs, MS Office setup files and gold standard of Windows activation.

---

### Note on Permissions

If you encounter issues like:
```text
permission denied while trying to connect to the docker API at unix:///var/run/docker.socket
```
Ensure your user is part of the `docker` group:

```bash
sudo usermod -aG docker $USER
```

*You will need to log out (or preferably reboot if feasible) and log back in for this to take effect.*

---

### Note on Updates and Restarts

Monitor updates and restarts at [localhost](http://localhost:8006/)