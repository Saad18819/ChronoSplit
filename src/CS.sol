// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.19;

import {IChronicle} from "./Interfaces/IChronicle.sol";
import {ISelfKisser} from "./Interfaces/ISelfKisser.sol";

contract Chrono{

  ISelfKisser immutable kisser;
  IChronicle immutable chronicle;

  constructor(address _kisser, address _chronicle){
    kisser = ISelfKisser(_kisser);
    chronicle = IChronicle(_chronicle);

  }


}
