// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.19;
import {IChronicle} from "../Interfaces/IChronicle.sol";

library PriceConverter{

    error InvalidPrice_PriceConverter();
    error StalePrice_PriceConverter();

function getPrice(IChronicle chronic) internal view returns(uint256 value,uint256 age){
  //  return (uint256 value,uint256 age) = chronic.readWithAge();
  // this is wrong coz in return u never initiate variable

  return chronic.readWithAge();
  
  /*
  OR
  (uint256 value,uint256 age) = chronic.readWithAge();
  return (value , age)
  
   */
    }


function getEthAmnt(uint256 usdAmnt , IChronicle chronic , uint256 maxTime) internal view returns(uint256 ethAmnt){

(uint256 value , uint256 age) = getPrice(chronic);

if(value == 0){
    revert InvalidPrice_PriceConverter();
}

if((block.timestamp - age)>maxTime){
    revert StalePrice_PriceConverter();
}

uint256 amntInEth = (usdAmnt*1e18)/value;

return amntInEth;


}




}