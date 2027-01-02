// SPDX-License-Identifier: MIT

pragma solidity 0.8.28;

import {Test} from "forge-std/Test.sol";
import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "../src/MarketPlace.sol";

contract MockTest is ERC721 {
    constructor() ERC721("MockNft", "MNFT") {}

    function mint(address to_, uint256 tokenId_) external {
        _mint(to_, tokenId_);
    }
}

contract MarketPlaceTest is Test {
    MarketPlace marketplace;

    MockTest mock;

    address random = vm.addr(1);
    address user = vm.addr(2);

    function setUp() public {
        vm.startPrank(random);

        marketplace = new MarketPlace();
        mock = new MockTest();

        vm.stopPrank();

        vm.startPrank(user);

        mock.mint(user, 0);

        vm.stopPrank();
    }

    function testMintNft() external view {
        //  vm.startPrank(user);

        //mock.mint(user,5);

        assertEq(mock.ownerOf(0), user);

        // vm.stopPrank();
    }

    function testListLowPrice() external {
        vm.startPrank(user);

        vm.expectRevert("Cantidad de precio insuficiente");
        marketplace.list(address(mock), 0, 0);

        vm.stopPrank();
    }

    function testListNotOwner() external {
        vm.startPrank(random);

        vm.expectRevert("U are not the owner of the NFT");
        marketplace.list(address(mock), 23, 0);

        vm.stopPrank();
    }

    function testList() external {
        vm.startPrank(user);

        (address sellerbefore,,,,) = marketplace.listings(address(mock), 0);

        marketplace.list(address(mock), 1 ether, 0);

        (address seller,,,,) = marketplace.listings(address(mock), 0);

        assertEq(sellerbefore, address(0));

        assertEq(seller, user);

        vm.stopPrank();
    }

    function testCancelListingWithoutBeingOwner() external {
        vm.startPrank(random);

        vm.expectRevert("U are no the provider of this NFT");
        marketplace.cancelList(address(mock), 0);

        vm.stopPrank();
    }



    function testCancelListingCorrectly() external {

        vm.startPrank(user);


                (address sellerbefore,,,,) = marketplace.listings(address(mock), 0);

        marketplace.list(address(mock), 1 ether, 0);

        (address seller,,,,) = marketplace.listings(address(mock), 0);

        assertEq(sellerbefore, address(0));

        assertEq(seller, user);


        (address cancelsellerbefore,,,,) = marketplace.listings(address(mock), 0);

        marketplace.cancelList(address(mock), 0);

        (address sellerafter,,,,) = marketplace.listings(address(mock), 0);

        assertEq(sellerafter, address(0));

        assertEq(cancelsellerbefore, user);

        vm.stopPrank();
    }
}

//proaas
