// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.19;

import {IChronicle} from "./Interfaces/IChronicle.sol";
import {ISelfKisser} from "./Interfaces/ISelfKisser.sol";
import {IWorldID} from "./Interfaces/IWorldID.sol";
import {ByteHasher} from "./helpers/ByteHasher.sol";
import {PriceConverter} from "./library/ChroniclePriceConverter.sol";

contract Chrono{

  error Chrono__DuplicateNullifier();
  error CreateBounty_Failed();

using ByteHasher for bytes;

  IChronicle private immutable chronicle;
  IWorldID private immutable worldId;
    uint256 private immutable externalNullifierHash;
    uint256 private constant GROUP_ID = 1; // 1 = Orb-verified unique human
    uint256 private constant bountyCounter; 

    mapping(uint256 bountyId => mapping(uint256 nullifierHash => bool)) private nullifierHashes;
    mapping(uint256 bountyId => Bounty structDet) private bountyStructDeets;

    //to track who registered (via World ID).
    mapping(uint256 bountyId => mapping(uint256 contributor => bool)) private trackWorldIdRegn;

// to track who got approved by the sponsors
    mapping(uint256 bountyId => mapping(uint256 contributor => bool)) private approvedBySpons;

// claimed or not
     mapping(uint256 bountyId => mapping(uint256 contributor => bool)) private claimedOrNot;


    






enum BountyState{
  OPEN,
  COMPLETED,
  EXPIRED
}

struct Bounty{
  address sponsor;
  uint256 usdPayout;
  uint256 maxContributorsAllowed;
  uint256 contributorsPaid; // to track how many contributors the contract have paid
  uint256 ethBalance; // how much eth left in the contract
  uint256 deadline;
  BountyState state;
}

event BountyCreated(uint256 usdPayoutPerContributor , uint256 maxContributors,uint256 durationInSec);



  constructor(address _kisser, address _chronicle , address _worldIdRouter,
        string memory _appId,
        string memory _actionId){

bountyCounter = 0;

// chronicle setup  
    chronicle = IChronicle(_chronicle);
ISelfKisser(_kisser).selfKiss(_chronicle); // no need to initialize it as state variable coz u gonna use that once only


// worldId setup
worldId = IWorldID(_worldIdRouter);
externalNullifierHash = abi.encodePacked(abi.encodePacked(_appId).hashToField(), _actionId).hashToField();

  }








// this function is part of WORLDID setup
  function registerForBounty(uint256 bountyId,uint256 root,uint256 nullifierHash,uint256[8] calldata proof) external {
        // 1. Check: block the same human from registering twice for this bounty
        if (nullifierHashes[bountyId][nullifierHash]) {
            revert Chrono__DuplicateNullifier();
        }

        // 2. Verify the ZK proof on-chain via World ID Router
        worldId.verifyProof( root,GROUP_ID,abi.encodePacked(msg.sender).hashToField(),nullifierHash,externalNullifierHash,proof);

// 3. Effect: mark this nullifier as used
        nullifierHashes[bountyId][nullifierHash] = true;
    }




   function createBounty(uint256 usdPayoutPerContributor , uint256 maxContributors,uint256 durationInSec) external payable returns(uint256 bountyId){
    
    if(msg.value<=0 || maxContributors==0 || durationInSec=0){
      revert CreateBounty_Failed();
    }

Bounty storage bounty = Bounty({
address sponsor: msg.sender,
  uint256 usdPayout:usdPayoutPerContributor,
  uint256 maxContributorsAllowed: maxContributors,
  uint256 contributorsPaid: 0,
  uint256 ethBalance: msg.value
  uint256 deadline: block.timestamp + durationInSec,
  BountyState state:BountyState.OPEN
});


emit BountyCreated(bounty.usdPayout,bounty.maxContributorsAllowed,bounty.deadline);


  




   }





}








/*
LEARNING


1.ISelfKisser is used once during deployment to put our contract address onto oracles whitelist
2.IChronicle used everytime whenever our protocol needs live market data
3.IWorldId actually does the work of making sure that any action performed by specific person only once
4.Bytehasher is needed for the IworldId verifyproof..the maths maths for worldId works with 248 bit num instead of 256 so bytehasher trims of 1 byte=8 bits so that mathId maths doesnt overflow


WORLD ID EXPLANATION


externalNullifierHash = Your App's ID Badge

It's just hash(appId + actionId). It makes sure a proof generated for someone else's app can't be copy-pasted into ChronoSplit.

nullifierHash = One-Time Entry Ticket

For every (human + your app + this bounty), World ID generates one unique anonymous ID number.

Saving nullifierHashes[bountyId][nullifierHash] = true stops the same human from registering twice with a burner wallet—without knowing who they are in real life.

signal (msg.sender) = Name Written on the Ticket

It locks the proof to the exact wallet calling registerForBounty(). If someone sees your proof in the mempool and tries to steal it from their own wallet, verifyProof() reverts because their msg.sender doesn't match.



 */
