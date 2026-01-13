import { LightningElement,api } from 'lwc';

export default class Mhp_CustomGoogleMapForFooter extends LightningElement {
    @api records = [];
    @api mapStyle;
    @api zoomLevel;
    mapMarkers = [];

    connectedCallback() {
        this.setMapData();
    }

    mapOptions = {
          'disableDefaultUI': true, 
          'draggable': false, 
          'zoomControl': false, 
          'scrollwheel': false 
        };

    setMapData() {
        var dataTemp = JSON.parse(JSON.stringify(this.records[0]));
        console.log("dataTemp",dataTemp);
        this.city = dataTemp.City;
        this.country = dataTemp.Country;
        this.state = dataTemp.State;
        this.street = dataTemp.Street;
        this.postalCode = dataTemp.PostalCode;

        this.mapMarkers = [
            {   
                location: {
                    City: this.city,
                    Country: this.country,
                    PostalCode: this.state,
                    State: this.street,
                    Street: this.postalCode 
                }                 
            }
        ];
    
    }
}