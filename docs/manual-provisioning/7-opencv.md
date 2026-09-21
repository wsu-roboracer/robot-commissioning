# OpenCV

Install pip

```sh
sudo apt install python3-pip
```

Install Jetson Stats Package

```sh
sudo pip install -U jetson-stats
```

Reboot the Jetson Nano

```sh
sudo reboot
```

Edit the .bashrc file to add the jeson-ai-lab file to the pip index, add the following line to the end of the file:

```
export PIP_INDEX_URL=https://pypi.jetson-ai-lab.io/jp6/cu126
```

Source the .bashrc file

```sh
source ~/.bashrc
```

Install opencv python

```sh
pip install opencv-python
```

Install dependencies

```sh
sudo apt install libhdf5-dev
sudo apt install libtesseract-dev
sudo apt install libatlas-base-dev
```
