// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.19;

import {IChronicle} from "./Interfaces/IChronicle.sol";
import {ISelfKisser} from "./Interfaces/ISelfKisser.sol";

contract Chrono{


  IChronicle private immutable chronicle;

  constructor(address _kisser, address _chronicle){
  
    chronicle = IChronicle(_chronicle);

  ISelfKisser(_kisser).selfKiss(_chronicle); // no need to initialize it as state variable coz u gonna use that once only


  }


}

/*
LEARNING


1.ISelfKisser is used once during deployment to put our contract address onto oracles whitelist
2.IChronicle used everytime whenever our protocol needs live market data
3.IWorldId actually does the work of making sure that any action performed by specific person only once
4.Bytehasher is needed for the IworldId verifyproof..the maths maths for worldId works with 248 bit num instead of 256 so bytehasher trims of 1 byte=8 bits so that mathId maths doesnt overflow





 */
