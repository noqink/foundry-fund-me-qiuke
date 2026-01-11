-include .env

deploy:
	@forge script script/DepolyFundMe.s.sol:DeployFundMe $(NETWORK_ARGS)
	
NETWORK_ARGS := --rpc-url $(SEPOLIA_RPC_URL) --private-key $(DEMO_PRIVATE_KEY) --broadcast --verify --etherscan-api-key $(ETHERSCAN_API_KEY) -vvvv

deploy-sepolia:
	@forge script script/DepolyFundMe.s.sol:DeployFundMe $(NETWORK_ARGS)