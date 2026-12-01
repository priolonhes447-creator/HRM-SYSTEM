<?php

function getNessReply(string $message): string {
    $question = strtolower(trim($message));
    $outsideScope = 'That question is outside the scope of the system developed by Nhes Anthony N. Priolo.';

    if (preg_match('/\b(who (made|built|developed)|developer|developed by|created by|nhes anthony)\b/', $question)) {
        return 'This HR system was developed by Nhes Anthony N. Priolo. You can find the system description in the About section.';
    }

    if (preg_match('/\b(ness|ai assistant|chat box)\b/', $question)) {
        return 'I’m Ness, the guide for this HR system developed by Nhes Anthony N. Priolo. I can explain the system’s modules, access, and recruitment, interview, onboarding, employee, certificate, and settings workflows. I do not answer questions outside this system’s scope.';
    }

    if (preg_match('/\b(dark mode|dark theme|light mode|theme|appearance)\b/', $question)) {
        return 'To change the dashboard appearance, open your Profile menu, choose Settings, then select Light or Dark under Appearance.';
    }

    if (preg_match('/\b(due date|due dates|deadline|medical document|health card|nbi document|sss document picture|pag-ibig document picture|psa picture|contract signed|orientation|role-specific training|initial training)\b/', $question)) {
        return 'Onboarding due dates are counted in calendar days from the checklist start: Medical Document — 3 weeks; Contract Signed — 5 days; Health Card — 30 days; NBI Document — 3 weeks; SSS Document Picture — 3 weeks; Pag-IBIG Document Picture — 3 weeks; PSA Picture — 3 weeks; Orientation & Company Policy Review — 2 weeks; Role-Specific Training — 4 weeks; Complete Required Initial Training — 3 weeks. Employees upload onboarding documents from User Account → My Onboarding. Successful uploads are saved to the Employee Profile and complete the matching document task.';
    }

    if (preg_match('/\b(onboarding|checklist|check list|onboard|employee id|employee number)\b/', $question)) {
        return 'After an applicant passes the interview and is completed as a hire, the system creates an employee record and Employee ID. Onboarding due dates are counted in calendar days from checklist start: Medical Document — 3 weeks; Contract Signed — 5 days; Health Card — 30 days; NBI Document — 3 weeks; SSS Document Picture — 3 weeks; Pag-IBIG Document Picture — 3 weeks; PSA Picture — 3 weeks; Orientation & Company Policy Review — 2 weeks; Role-Specific Training — 4 weeks; Complete Required Initial Training — 3 weeks. Employees review their checklist and upload onboarding documents in User Account → My Onboarding. Successful uploads are saved to their Employee Profile and complete the matching document task. HR can review onboarding progress from New Hire Onboarding.';
    }

    if (preg_match('/\b(certificate|mark as received|already received|proceed to employee record|employee module|unhired employee|unhired module)\b/', $question)) {
        return 'These are Admin-only employee-category actions. In Employee Records Management, use Complete to move an employee to Employee, or Unhired to move them to Unhired after entering a reason. In Employee, View Certificate opens the downloadable Certificate of Employment; Mark as Received records that it was received. Proceed to Employee Record opens the linked employee record. The HR account cannot access these Admin-only Employee and Unhired modules.';
    }

    if (preg_match('/\b(interview|schedule|qualified|not qualified|no show|did not pass|first interview|final interview)\b/', $question)) {
        return 'In Applicant Management → Applicants, select Not Qualified and enter a reason to move an applicant to Applicants Marked as Not Qualified. To compare a submitted PDF resume with position requirements, open Resume Screening; results are a guide and should be verified before making a decision. For a qualified applicant, choose Proceed to Interview, then set the interview date, time, interviewer, and location in Schedule Interview. Confirming the schedule sends the interview details to the applicant’s email; the applicant then appears in First Interview. In First Interview, choosing Complete prompts you to Schedule for Final Interview. Once scheduled, the applicant appears in Final Interview. In Final Interview, choosing Complete moves the candidate to onboarding.';
    }

    if (preg_match('/\b(recruitment|applicant|application|applying|apply|pipeline|portal|new hire)\b/', $question)) {
        return 'Applicants submit their details through the HR Recruitment Portal. HR reviews and manages applications in Applicant Management. Use Resume Screening to compare searchable PDF resume evidence with the listed qualifications for Driver, Staff, Cashier, and Team Leader; a missing resume match is not proof that the applicant lacks a qualification. HR records a decision in Applicant Management, then successful applicants move through interview scheduling and, if hired, onboarding.';
    }

    if (preg_match('/\b(password|forgot|reset password|verification code|otp)\b/', $question)) {
        return 'On the sign-in page, choose Forgot Password and enter your registered email. Enter the six-digit verification code sent to that email, then set and confirm a new password. If needed, use Resend Code.';
    }

    if (preg_match('/\b(profile|account|sign in|sign-in|login|log in|role|permission|access)\b/', $question)) {
        return 'Sign in with your account to open the dashboard. Employees can update personal details in My Profile & Bank Info and upload onboarding documents in My Onboarding. Uploaded documents are saved to the matching Employee Profile. HR can manage recruitment, interviews, and onboarding. Admin accounts also have access to the Employee and Unhired employee-category modules, certificate controls, and user-account management. The HR account does not have those Admin-only controls.';
    }

    if (preg_match('/\b(hrms|hr system|this system|the system|system workflow|workflow)\b/', $question)) {
        return 'The workflow starts with an application through the HR Recruitment Portal. HR reviews applications in Applicant Management, can compare resume evidence in Resume Screening, marks unqualified applicants with a reason, and advances qualified applicants to interview scheduling. Interview outcomes determine whether the applicant continues to onboarding. After hire completion, the employee receives an Employee ID, appears in Employee Records, and completes onboarding. Employees upload their required documents in User Account → My Onboarding; each successful upload is saved to their Employee Profile. Admin additionally manages Employee/Unhired categories and certificate receipt. Dark Mode is available in Settings.';
    }

    return $outsideScope;
}
