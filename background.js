// Function to set the default icon when an error occurs or data is unavailable.
function setDefaultIcon() {
  const iconPaths = {
    "16": "icons/default_16.png",
    "32": "icons/default_32.png",
    "48": "icons/default_48.png",
    "128": "icons/default_128.png"
  };
  chrome.action.setIcon({ path: iconPaths });
  console.log("Icon set to default.");
}

// Function to fetch the user's IP geolocation and update the extension icon.
function updateIconBasedOnIP() {
  fetch("https://ipapi.co/json/")
    .then(response => {
      if (!response.ok) {
        throw new Error(`Network response was not ok (HTTP ${response.status})`);
      }
      return response.json();
    })
    .then(data => {
      if (data && data.country) {
        const countryCode = data.country.toLowerCase();
        const iconPaths = {
          "16": `icons/${countryCode}_16.png`,
          "32": `icons/${countryCode}_32.png`,
          "48": `icons/${countryCode}_48.png`,
          "128": `icons/${countryCode}_128.png`
        };

        chrome.action.setIcon({ path: iconPaths }, () => {
          if (chrome.runtime.lastError) {
            console.error(`Error setting icon for country ${data.country}. This might mean the icon file is missing.`, chrome.runtime.lastError.message);
            setDefaultIcon();
          } else {
            console.log(`Extension icon updated for country ${data.country}`);
          }
        });
      } else {
        console.error("Country information not available from IP API.");
        setDefaultIcon();
      }
    })
    .catch(error => {
      console.error("Error fetching IP geolocation data:", error);
      setDefaultIcon();
    });
}

// On installation, create an alarm to update the icon periodically.
chrome.runtime.onInstalled.addListener(() => {
  console.log("Extension installed. Creating alarm.");
  // Use a longer period to avoid exceeding API rate limits. 15 minutes is a good starting point.
  chrome.alarms.create("updateCountryIcon", { periodInMinutes: 15 });
  updateIconBasedOnIP(); // Also update immediately on install
});

// On startup, just update the icon. The alarm should already be set.
chrome.runtime.onStartup.addListener(() => {
  console.log("Browser startup. Updating icon.");
  updateIconBasedOnIP();
});

// Listen for the alarm event and update the icon.
chrome.alarms.onAlarm.addListener((alarm) => {
  if (alarm.name === "updateCountryIcon") {
    console.log("Alarm triggered. Updating icon.");
    updateIconBasedOnIP();
  }
});

// Listen for clicks on the extension's icon and update the icon immediately.
chrome.action.onClicked.addListener(() => {
  console.log("Icon clicked. Forcing update.");
  updateIconBasedOnIP();
});
