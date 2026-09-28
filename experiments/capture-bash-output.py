import subprocess

bash_command = input("Please enter a bash command to run through Python:\n")

bash_output = subprocess.run(
    bash_command.split(), capture_output=True).stdout.decode()

print("bash_output decoded:")
print(bash_output)
