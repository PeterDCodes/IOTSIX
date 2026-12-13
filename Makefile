.PHONY: keys apisix-setup project
keys:
	bash keys/makeKeys.sh

apisix-setup:
	bash APISIX/scripts/self-cert.sh && bash APISIX/scripts/setup.sh

project:
	bash APISIX/project.sh
