import { LightningElement, track,api } from 'lwc';

export default class CustomGooglemapPOC extends LightningElement {
    @api selectedvaue;
    @api mapMarkers;
    @api selectedMarkerValue;
    connectedCallback() {
        this.setMapData();
    }
    setMapData(){
        this.mapMarkers = [
            {
                location: {
                    // Location Information
                    City: 'San Francisco',
                    Country: 'USA',
                    PostalCode: '94105',
                    State: 'CA',
                    Street: '50 Fremont St',
                },
    
                // For onmarkerselect
                value: this.mapMarkers,
                // Extra info for tile in list & info window
                icon: 'standard:account',
                title: 'Julies Kitchen', // e.g. Account.Name
                description: 'This is a long description',
            }
        ];
    
        this.selectedMarkerValue = this.mapMarkers;
    }
    
    handleMarkerSelect(event) {
        console.log("event",event);
        console.log("event", event.target.selectedMarkerValue);
        this.selectedMarkerValue = event.target.selectedMarkerValue;
    }
}