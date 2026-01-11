// SPDX-License-Identifier: MIT

// 1. deploy mocks when we are on a local anvil chain
// 2. keep track of contract addresses across different chains
// like sepolia testnet/ mainnet

pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "../test/mocks/MockV3Aggregator.sol";

contract HelperConfig is Script {
    // if we are on a local anvil chain, we deploy mocks
    // and return the address of the mock
    // otherwise, return the address of the price feed contract
    
    // Chain IDs
    uint256 public constant SEPOLIA_CHAIN_ID = 11155111;
    
    // Price Feed Addresses
    address public constant SEPOLIA_ETH_USD_PRICE_FEED = 0x694AA1769357215DE4FAC081bf1f309aDC325306;
    
    // Mock Aggregator Parameters
    uint8 public constant DECIMALS = 8;
    int256 public constant INITIAL_PRICE = 2000e8;
    
    NetWorkConfig public netWorkConfig;

    constructor() {
        if (block.chainid == SEPOLIA_CHAIN_ID) {
            netWorkConfig = getSepoliaEthUsdPriceFeedAddress();
        } else {
            netWorkConfig = getAnvilEthUsdPriceFeedAddress();
        }
    }

    struct NetWorkConfig {
        address priceFeedAddress;
    }

    function getSepoliaEthUsdPriceFeedAddress() public pure returns (NetWorkConfig memory) {
        return NetWorkConfig({priceFeedAddress: SEPOLIA_ETH_USD_PRICE_FEED});
    }

    function getAnvilEthUsdPriceFeedAddress() public returns (NetWorkConfig memory) {
        if (netWorkConfig.priceFeedAddress != address(0)) {
            return netWorkConfig;
        }

        vm.startBroadcast();
        MockV3Aggregator mockV3Aggregator = new MockV3Aggregator(DECIMALS, INITIAL_PRICE);
        vm.stopBroadcast();
        return NetWorkConfig({priceFeedAddress: address(mockV3Aggregator)});
    }
}