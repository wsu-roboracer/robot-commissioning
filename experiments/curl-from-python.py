import subprocess

IMG_URL = "https://raw.githubusercontent.com/samuelswank/PortfolioImages/refs/heads/main/1_3Bv6GXyh2YksJxFBGEJWQg.webp"
TARGET_DIR = "./experiments/curl-files/"

subprocess.run(["mkdir", TARGET_DIR])

try:
    subprocess.run(
        ["curl", '-L', "-o", f"{TARGET_DIR}image.webp", IMG_URL], check=True)
    print("Repository cloned successfully.")
except subprocess.CalledProcessError as err:
    print(f"curl faild: {err}")
except FileNotFoundError:
    print("Error: 'curl' command not found. Please ensure that curl is installed in your path")
