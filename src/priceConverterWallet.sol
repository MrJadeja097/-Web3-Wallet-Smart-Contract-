// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {AggregatorV3Interface} from "../lib/chainlink-brownie-contracts/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

library priceConverter {

    // function getPriceOfOneEth() public view returns (uint256) { // Will return the price of 1 Eth in US Dollars.
        
    // AggregatorV3Interface pc = AggregatorV3Interface(0x694AA1769357215DE4FAC081bf1f309aDC325306);
    // (,int256 ethToUsdPrice,,,) = pc.latestRoundData();

    // return uint256(ethToUsdPrice * 1 * 10 ** 10);
    // }

function getPriceOfEth(uint256 ehtAmount, AggregatorV3Interface pricefeed) public view returns (uint256) {

    // uint256 ethprice = getPriceOfOneEth();
    // AggregatorV3Interface pc = AggregatorV3Interface(0x694AA1769357215DE4FAC081bf1f309aDC325306);
    (,int256 ethToUsdPrice2,,,) = pricefeed.latestRoundData();

    uint256 ethprice = uint256(ethToUsdPrice2 * 1e10);

    uint256 theLastAnswer = (ehtAmount * ethprice) / 1e18;

    return theLastAnswer;
    }
}