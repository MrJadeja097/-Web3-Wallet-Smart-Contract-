// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script} from "../lib/forge-std/src/Script.sol";
import {MockV3Aggregator} from "../test/Mocks/MockV3Aggregator.sol";

contract helperConfig is Script {
    struct NetworkConfig {
        address pricefeed;
    }

    NetworkConfig public activeNetworkConfig;

    uint8 DECIMAL = 8;
    int256 INITIAL_PRICE_FOR_ETH_USD = 2000e8;

    constructor() {
        if (block.chainid == 11155111) {
            activeNetworkConfig = GetSepoliaEthConfig();
        } else {
            activeNetworkConfig = GetAnvilEthConfig();
        }
    }

    function GetSepoliaEthConfig() public pure returns (NetworkConfig memory) {
        // NetworkConfig memory sepoliaConfig = NetworkConfig(0x694AA1769357215DE4FAC081bf1f309aDC325306) ;
        NetworkConfig memory sepoliaConfig = NetworkConfig({
            pricefeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306
        });

        return sepoliaConfig;
    }

    function GetAnvilEthConfig() public returns (NetworkConfig memory) {
        if (activeNetworkConfig.pricefeed != address(0)) {
            return activeNetworkConfig;
        }
        vm.startBroadcast();
        // MockV3Aggregator mockPriceFeed = new MockV3Aggregator(8, 2000e8);
        MockV3Aggregator mockPriceFeed = new MockV3Aggregator(DECIMAL, INITIAL_PRICE_FOR_ETH_USD );
        vm.stopBroadcast();

        NetworkConfig memory anvilConfig = NetworkConfig(address(mockPriceFeed));
        return anvilConfig;
    }
}
 // here we can have ether mainnet and also we can setup the local test-net options for testing, moreover we can also add the local custome test-nets in metamask wallet account also
 // In local we have anvil & ganache blockchains. 