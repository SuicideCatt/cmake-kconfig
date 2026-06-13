import os, sys

names = sys.argv[1].split(';')
paths = sys.argv[2].split(';')
out = sys.argv[3]

with open(out, 'w') as file:
	for i in range(len(names)):
		file.write(f"menu \"{names[i]}\"\n")
		file.write(f"\tsource \"{paths[i]}\"\n")
		file.write(f"endmenu\n\n")
