# Windows-on-Docker

Containerized Windows 11 for running the niche applications not available for Linux(Yet!).

## Quick Start

### 1. Installation

Run the included setup script to install dependencies and pull the Windows image(Windows 11 IoT LTSC):

```bash
chmod +x setup.sh
./setup.sh
```

Feel free to use your own version of Windows 11, download links are available on [Massgrave.dev](https://massgrave.dev/)

### 2. Launch & Connect

Run the main script to start the container and automatically launch the RDP session once Windows is ready:

```bash
chmod +x run-windows.sh
./run-windows.sh
```

---

## Credits & Acknowledgments

This setup is built upon the incredible work of the following projects:

* **[Dockur/Windows](https://github.com/dockur/windows)** - For maintaining the Docker image that makes Windows-on-Linux possible and performant.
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

*You will need to log out and back in for this to take effect.*