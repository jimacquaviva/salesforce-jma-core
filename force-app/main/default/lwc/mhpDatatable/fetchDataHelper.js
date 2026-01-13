//fetchDataHelper.js
let fetchDataHelper = {

    "columns": [
        {
            "fieldName": "ClaimUrl",
            "label": "Claim #",
            "searchable": false,
            "sortable": true,
            "type": 'url',
            "typeAttributes": {
                "label": { "fieldName": 'Claim' },
                "target": '_self'
            },
        },
        {
            "fieldName": "MemberUrl",
            "label": "Member Name",
            "searchable": false,
            "sortable": true,
            "type": 'url',
            "typeAttributes": {
                "label": { "fieldName": 'MemberName' },
                "target": '_self'
            },
        },
        {
            "fieldName": "DOB",
            "label": "Date of Birth",
            "searchable": false,
            "sortable": true
        },
        {
            "fieldName": "ServiceDate",
            "label": "Service Date",
            "searchable": false,
            "sortable": true
        },
        {
            "fieldName": "TotalBilled",
            "label": "Total Billed",
            "searchable": false,
            "sortable": true
        },
        {
            "fieldName": "PlanResponsibility",
            "label": "Plan Responsibility",
            "searchable": false,
            "sortable": true
        },
        {
            "fieldName": "MemberResponsibility",
            "label": "Member Responsibility",
            "searchable": false,
            "sortable": true
        },
        {
            "fieldName": "Status",
            "label": "Status",
            "searchable": false,
            "sortable": true
        }
    ]
}

export default fetchDataHelper