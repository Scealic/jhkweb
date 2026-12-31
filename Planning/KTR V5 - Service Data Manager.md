# KTRV5 - Service Data Manager



## Ribbon

Tab: Kelly Manager

Panel: General

## Description

User interface for a lead detailer to manager the colors and activity code for systems/services. No longer will centralize these values in sql server. Each revit project will be able to specify their own values. Each projects data files (whatever form it winds up being) will be synced to other collaborators via forma. I need to discover if there is a way to notify all other collaborators that updates occurred. Perhaps it will just sync and none will need to do anything. It would be nice if anytime a new fabrication  service is added to a project, the tool would automatically open up and the new service was added to the data file. Additional information about color and activity code would be required for each service. Not sure yet how to handle  fabrication services that are removed from a project. Seems fitting that the data would be removed from the data file or at least marked as deleted. IF the data file does not exist for a project it should be created by adding all loaded fabrication services to the data file. 



## Technologies

MVVM

WPF

JSON or SQLite





## Data

Source Type: JSON OR SQLite (not sure if i can prevent the locking of sqlite when KTR is running.)

Loosely base on the csv data files 

* "C:\Program Files\JH Kelly\Kelly Tools For Revit\V5\Data\System.csv"
* "C:\Program Files\JH Kelly\Kelly Tools For Revit\V5\Data\ServiceData.csv"



### JSON Structure

{
  "Systems": [
    {
      "Name": "",
      "Abbreviation": "",
      "Services": [
        {
          "Name": "",
          "Abbreviation": "",
          "ColorRed": 0,
          "ColorGreen": 0,
          "ColorBlue": 0,
          "ActivityCode": ""
        }
      ],
      "ColorRed": 0,
      "ColorGreen": 0,
      "ColorBlue": 0,
      "ActivityCode": ""
    }
  ]
}