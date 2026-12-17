// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.19;
import {IChronicle} from "../Interfaces/IChronicle.sol";

library PriceConverter{

function getPrice(IChronicle chronic) internal pure returns(uint256 value,uint256 age){
    return (uint256 value , uint256 age) = IChronicle.readWithAge();
    }


function getEthAmnt(uint256 usdAmnt , IChronicle chronic) internal pure returns(uint256 ethAmnt){

(uint256 value ,"") = getPrice(chronic);
uint256 amntInEth = (usdAmnt*1e18)/value;

return amntInEth;


}




}