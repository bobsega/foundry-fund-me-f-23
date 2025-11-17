// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "../test/mocks/MockV3Aggregator.sol";

contract HelperConfig is Script {
    struct NetworkConfig {
        address priceFeed;
    }

    NetworkConfig public activeNetworkConfig;

    address constant SEPOLIA_FEED = 0x694AA1769357215DE4FAC081bf1f309aDC325306;

    constructor() {
        if (block.chainid == 11155111) {
            activeNetworkConfig = getSepoliaConfig();
        } else {
            activeNetworkConfig = getAnvilConfig();
        }
    }

    // -----------------------
    // SEPOLIA CONFIG
    // -----------------------
    function getSepoliaConfig() public pure returns (NetworkConfig memory) {
        return NetworkConfig({priceFeed: SEPOLIA_FEED});
    }

    // -----------------------
    // ANVIL / LOCAL CONFIG
    // -----------------------
    function getAnvilConfig() public returns (NetworkConfig memory) {
        // Deploy mock price feed when local testing
        vm.startBroadcast();
        MockV3Aggregator mock = new MockV3Aggregator(
            8, // decimals
            2000e8 // price
        );
        vm.stopBroadcast();

        return NetworkConfig({priceFeed: address(mock)});
    }
}
