.PHONY: keys apisix-setup
keys:
	bash keys/makeKeys.sh

apisix-setup:
	cd APISIX && bash setup.sh
