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

    function testBuyNftWithoutRealPrice() external {
        vm.startPrank(user);

        marketplace.list(address(mock), 1 ether, 0);

        vm.stopPrank();

        // -----------------------------------------

        vm.startPrank(random);

        vm.deal(random, 2 ether);

        vm.expectRevert("Incorrect price");

        marketplace.buyNft{value: 0.5 ether}(address(mock), 0);

        vm.stopPrank();
    }

    function testBuyNftWithoutListing() external {
        vm.startPrank(random);

        vm.deal(random, 2 ether);

        vm.expectRevert("list dont exist");

        marketplace.buyNft(address(mock), 0);

        vm.stopPrank();
    }



     function testBuyNftCorrectly () external {

        vm.startPrank(user);

        marketplace.list(address(mock), 1 ether, 0);
        
        ERC721(mock).approve(address(marketplace) , 0);


        vm.stopPrank();

        // -----------------------------------------  

        uint256 precioNft = 1 ether;
        uint256 balanceRandom = 2 ether;
        (,,,,uint256 fees) = marketplace.listings(address(mock), 0);





        vm.startPrank(random);

        vm.deal(random, balanceRandom);

        (address sellerbefore,,,,) = marketplace.listings(address(mock), 0);

        uint256 balanceRandombefore = address(random).balance;

        uint256 balanceAddressbefore = address(marketplace).balance;


        marketplace.buyNft{value : precioNft }(address(mock), 0);

        uint256 balanceAddressafter = address(marketplace).balance;

        uint256 balanceRandomafter = address(random).balance;

        (address sellerafter,,,,) = marketplace.listings(address(mock), 0);


        assertEq(balanceAddressafter, fees , "Balance despues ");
        assertEq(balanceAddressbefore, 0 , " Balance antes");
        assertEq(sellerbefore, user , "Vendedor antes ");
        assertEq(sellerafter , address(0) , "Vendedor despues");
        assertEq(balanceRandombefore,balanceRandom , "Balance del comprador antes ");
        assertEq(balanceRandomafter, balanceRandom - precioNft , "Balance del comprador despues ");
        assertEq(address(user).balance, precioNft - fees);
        assertEq(mock.ownerOf(0), random , "Owner nuevo ");
    

        vm.stopPrank();


    }
}

//proaas
