import { LightningElement, wire } from 'lwc';
import getCurrentUserDetails from '@salesforce/apex/UserInfoController.getCurrentUserDetails';

export default class UserInfo extends LightningElement {
    userName;
    userEmail;
    userDepartment;
    userTitle;
    userUsername;
    userLastLogin;
    userImage;
    currentTimeOfDay;
    currentBgColor; // Store the background color based on time of day
    currentTextColor; // Store the text color based on time of day

    @wire(getCurrentUserDetails)
    wiredUser({ data, error }) {
        if (data) {
            this.userName = data.Name;
            this.userEmail = data.Email;
            this.userDepartment = data.Department;
            this.userTitle = data.Title;
            this.userUsername = data.Username;
            this.userImage = data.Profile_Photo_URL__c; // Ensure this is the correct field for the profile photo
            this.userLastLogin = data.LastLoginDate ? new Date(data.LastLoginDate).toLocaleString() : 'Not Available';
            this.setCurrentDateTime();
        } else if (error) {
            console.error("Error retrieving user data", error);
        }
    }

    connectedCallback() {
        this.setCurrentDateTime();
    }

    setCurrentDateTime() {
        // Get the current time in Dubai (GMT+4)
        const currentDate = new Date().toLocaleString("en-US", { timeZone: "Asia/Dubai" });
        const localDate = new Date(currentDate); // Convert to Date object

        this.currentTime = localDate.toLocaleTimeString();
        this.currentDay = localDate.toLocaleDateString(undefined, { weekday: 'long' });
        this.currentTimeOfDay = this.getGreetingBasedOnTime(localDate.getHours());
        this.setBackgroundColor(localDate.getHours());
    }

    getGreetingBasedOnTime(hour) {
        if (hour < 12) {
            return 'Good Morning';
        } else if (hour < 18) {
            return 'Good Afternoon';
        } else {
            return 'Good Evening';
        }
    }

    setBackgroundColor(hour) {
        // Set the background color and text color based on the time of day
        if (hour < 12) {
            // Morning: Light background and dark text
            this.currentBgColor = '#ffffff'; // White background
            this.currentTextColor = '#002349'; // Dark blue text
        } else if (hour < 18) {
            // Afternoon: Light background and dark text
            this.currentBgColor = '#f5f6fa'; // Light grey background
            this.currentTextColor = '#002349'; // Dark blue text
        } else {
            // Evening: Dark background and white text
            this.currentBgColor = '#002349;'; // Dark background
            this.currentTextColor = '#ffffff'; // White text
        }
    }
}