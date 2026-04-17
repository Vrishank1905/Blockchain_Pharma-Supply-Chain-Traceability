// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract PharmaSupplyChain {

    enum Role { None, Manufacturer, Distributor, Pharmacy }

    struct Batch {
        string batchId;
        string medicineName;
        string manufacturerName;
        uint expiryDate;
        address currentOwner;
        address[] ownershipHistory;
        bool exists;
    }

    mapping(string => Batch) public batches;
    mapping(address => Role) public roles;

    address public regulator;

    event RoleAssigned(address indexed user, Role role);
    event BatchCreated(string batchId, address indexed manufacturer);
    event OwnershipTransferred(string batchId, address indexed newOwner);

    constructor() {
        regulator = msg.sender;
        roles[msg.sender] = Role.Manufacturer;
    }

    modifier onlyRole(Role _role) {
        require(roles[msg.sender] == _role, "Unauthorized role");
        _;
    }

    function assignRole(address _user, Role _role) public {
        require(msg.sender == regulator, "Only regulator can assign roles");

        roles[_user] = _role;

        emit RoleAssigned(_user, _role);
    }

    function createBatch(
        string memory _batchId,
        string memory _medicineName,
        string memory _manufacturerName,
        uint _expiryDate
    ) public onlyRole(Role.Manufacturer) {

        require(!batches[_batchId].exists, "Batch already exists");

        Batch storage newBatch = batches[_batchId];

        newBatch.batchId = _batchId;
        newBatch.medicineName = _medicineName;
        newBatch.manufacturerName = _manufacturerName;
        newBatch.expiryDate = _expiryDate;
        newBatch.currentOwner = msg.sender;
        newBatch.exists = true;

        newBatch.ownershipHistory.push(msg.sender);

        emit BatchCreated(_batchId, msg.sender); 
    }

    function transferOwnership(
        string memory _batchId,
        address _newOwner
    ) public {

        require(batches[_batchId].exists, "Batch not found");

        Batch storage batch = batches[_batchId];

        require(msg.sender == batch.currentOwner, "Not current owner");

        batch.currentOwner = _newOwner;
        batch.ownershipHistory.push(_newOwner);

        emit OwnershipTransferred(_batchId, _newOwner);
    }

    function verifyBatch(string memory _batchId)
        public
        view
        returns (
            string memory,
            string memory,
            string memory,
            uint256,
            address
        )
    {
        require(batches[_batchId].exists, "Batch not found");

        Batch memory b = batches[_batchId];

        return (
            b.batchId,
            b.medicineName,
            b.manufacturerName,
            b.expiryDate,
            b.currentOwner
        );
    }

    function getOwnershipHistory(string memory _batchId)
        public
        view
        returns (address[] memory)
    {
        require(batches[_batchId].exists, "Batch not found");
        return batches[_batchId].ownershipHistory;
    }
}