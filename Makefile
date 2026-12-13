.PHONY: keys apisix-setup
keys:
	bash keys/makeKeys.sh

apisix-setup:
	bash APISIX/tls/self-cert.sh && bash APISIX/setup.sh
