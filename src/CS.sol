// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.19;

import {IChronicle} from "./Interfaces/IChronicle.sol";
import {ISelfKisser} from "./Interfaces/ISelfKisser.sol";

contract Chrono{

  ISelfKisser immutable kisser;

  constructor(address _kisser){
    kisser = ISelfKisser(_kisser);

  }


}
