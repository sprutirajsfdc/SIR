import { LightningElement, wire } from 'lwc';
import getCurrentUserDetails from '@salesforce/apex/UserInfoController.getCurrentUserDetails';
export default class User extends LightningElement {
 userName;
    userEmail;
    userDepartment;
    userTitle;
    userUsername;
    userLastLogin;
    agentPhotoUrl;
    currentTimeOfDay;
    currentBgColor;
    currentTextColor;

    @wire(getCurrentUserDetails)
    wiredUser({ data, error }) {
        if (data) {
            this.userName = data.Name;
            this.userEmail = data.Email;
            this.userDepartment = data.Department;
            this.userTitle = data.Title;
            this.userUsername = data.Username;
            this.agentPhotoUrl = data.FullPhotoUrl; // ✅ Correct field for profile photo
            this.userLastLogin = data.LastLoginDate
                ? new Date(data.LastLoginDate).toLocaleString()
                : 'Not Available';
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
        const currentDate = new Date().toLocaleString("en-US", {
            timeZone: "Asia/Dubai"
        });
        const localDate = new Date(currentDate);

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
        if (hour < 12) {
            this.currentBgColor = '#ffffff'; // Morning
            this.currentTextColor = '#002349';
        } else if (hour < 18) {
            this.currentBgColor = '#f5f6fa'; // Afternoon
            this.currentTextColor = '#002349';
        } else {
            this.currentBgColor = '#002349'; // Evening
            this.currentTextColor = '#ffffff';
        }
    }
}