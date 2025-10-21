import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/package/select_date_widget.dart';

class AddNewAppointmentDialog extends StatelessWidget {
  const AddNewAppointmentDialog({super.key});

  @override
  Widget build(BuildContext context) {
    PickAppointmentController appointmentController = PickAppointmentController();
    return Dialog(
      child: SizedBox(
        height: Get.height * 0.4,
        width: Get.width * 0.5,
        child: LayoutBuilder(
          builder: (context, size) => Container(
            decoration: const BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(10))),
            child: Column(
              children: [
                //bug,
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: size.maxWidth * 0.08),
                  child: PickAppointment(
                    controller: appointmentController,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/*
in flutter
i wont to build my own database using sqflite ,
now after i install the package i wont you to make a class which response to create the tables
let's name it with DataBaseCenter
the table i wont you to create are
1- patient
  it will contain => name , age , gender , contact , total_cost , note , user_image_path

2- appointment
  it will contain => the date in form like 2024-12-08 22:00 , and a foreign key refer to the patient, and a note (it may be empty)

3- payment
  it will contain => a date just like appointment , the amount of money , and a foreign key refer to the patient

4 - static_states
   it will contain => a name of state , a description about it , and a bool variable with name active and it will be default true

 5 - medical_condition => it will contain a foreign key from the state , foreign key from the patient , a description , tooth_rank ( an integer number refer to one of the tooth )

 6- medical_image
   it will contain => a foreign key refer to the patient , and a string path

  after you create this class
  let's generate another one in another cell

  the class name will be DataBaseConductor
  this class will provide the functions which will dell with the database
  let's define them function by function

  1- addNewPatient
   it will take ( name , age , gender , contact , total_cost , user_image_path , a list of medical_images , the note ) as a parameters
   and it will store it in the database
   notice that it may be some value null so make it all nullAble except the name

  2 - getAllPatient
  this will return a list contain all the patient in the database as a List of <DPatient> which is a class
  contain 3 required attribute which is the name and the user_image_path and the id
  and the class will also contain some optional attribute which is the name , age , gender , total_cost , contact , the note
  please generate the class in a single cell

  3 - getPatientAppointments
   it will take the id of the user as a parameter
   and it will return all the appointments to the same patient
   it will be a List <DAppointments>
   which is class contain 3 attribute the id , the date as String , the note , the id of the patient

   4- getPatientPayments
   it will do the same as the previous function
   and the result will be a List<DPayments>
   which contain the amount of money also

   5- getPatientMedicalImages
   it will take the id
   and it will return a list of <String> contain all the paths of the medical_image to the same patient

   6 - getPatientBasicInfo
   it will take the id of the patient
   it will return an object form the class DPatient with all is attribute


   7 - getPatientMedicalCondition
   it will take the id of the patient and return all the medical condition to the same patient
   as a List <DMedicalPatient>
   which is a class contain the state name ( it must get it from the table static_states ) , the tooth_rank , the description , the id

   8 - updateMedicalCondition
   it will take the id of the medical_condition and the new description
   and set it in the database


   9 - addNewPatientSession
   it will take four parameter which is the ( amount of money )  and ( current_appointment_note) and the id of the patient and the next_appointment_date
   if the amount of money are not null you will set a new payment in the database by the date of now .
   another thing  the (current_appointment_note ) will be set a value of the 'note' in the table appointment in the last appointment to the
   patient with the same id as the parameter
   then you will create now appointment in the database with the new appointment


   10 - getStaticStates
   it will return a list<DStaticState> which is a class contain three attribute
   the id and the name and the description
   notice that it will return the state which it active value are true


   11 - addNewStaticState
   it will take two string value
   the name and the description you will set then in the database in the table static_states


   12 - deleteStaticState
   it will take the id of the static state and our job is to turn the 'active' value to false


   13 - getUnDoneAppointments
   it will get the appointments from the date of now and up
   and it will return a list<DAppointment>

   14 - getAllAppointments
   it will get all the appointments from the database


   15 - editAnAppointment
   it will take the new appointment and the id of the appointment and your job is to eidt it in the database


   16 - deletePatient
   it will take the id of the patient and your work is to remove it
   from the table patient
   and remove all of it appointments and payment and medical_image and medical_state


   17 - editPatient
   it will take the same parameter as addNewPatient and the id of the patient
   and it will replace the old date with the new date on the database

   18 - deleteAppointment
   it will take the id of the appointments
   and remove it from the database

   19 - deletePayment
   it will take the id of the payment

   20 - deleteMedicalImage
   it will take the id of the medical image and delete it from the database


   21 - editPayment


   22 - editStaticState
   it will take the id of the static state and the new name or description and our work is to update it on the database


   i think that is all
   please generate each class in a cell
   and make sure to generate the class which start with D also
   and can you suggest any another required function
   if yes tell me about them and if i see that they are necessary we will create them


 */
