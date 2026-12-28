// SPDX-License-Identifier: MIT

pragma solidity 0.9.0;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";

contract MarketPlace is Ownable {
    struct Listing {


        address seller;
        address nftAddress;
        uint256 price;
        uint256 tokenId;
    }

    mapping(address nftCollection => mapping(uint256 tokenId => Listing infoNft)) listings;

    constructor() Ownable(msg.sender) {}

    //Buy 
    
    function list (address nftaddress_  , uint256 price_ , uint256 tokenId_) external {

        Listing memory listing_ = Listing ({ //Lo primero que hagoe s crear un objeto Listing para que 

            seller : msg.sender,
            nftAddress : nftaddress_,
            price : price_,
            tokenId : tokenId_
        });


        listings[nftaddress_][tokenId_] = listing_;


    }


    //List Nft
    //Unlist Nft
}
