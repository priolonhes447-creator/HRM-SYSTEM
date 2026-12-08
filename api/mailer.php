<?php

use PHPMailer\PHPMailer\PHPMailer;

$autoload = __DIR__ . '/../vendor/autoload.php';
if (!file_exists($autoload)) {
    throw new RuntimeException('Email service is not installed. Run composer install in the project root.');
}
require_once $autoload;

function sendViaResend(string $recipient, string $subject, string $htmlBody, string $textBody): void {
    if (!RESEND_API_KEY || !MAIL_FROM_ADDRESS) {
        throw new RuntimeException('Resend email settings are incomplete.');
    }
    if (!function_exists('curl_init')) {
        throw new RuntimeException('The cURL extension is required for Resend email delivery.');
    }

    $payload = json_encode([
        'from' => MAIL_FROM_NAME . ' <' . MAIL_FROM_ADDRESS . '>',
        'to' => [$recipient],
        'subject' => $subject,
        'html' => $htmlBody,
        'text' => $textBody
    ], JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
    if ($payload === false) {
        throw new RuntimeException('Unable to encode the Resend email request.');
    }

    $curl = curl_init('https://api.resend.com/emails');
    if ($curl === false) {
        throw new RuntimeException('Unable to initialize the Resend email request.');
    }

    try {
        if (!curl_setopt_array($curl, [
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_POST => true,
            CURLOPT_POSTFIELDS => $payload,
            CURLOPT_HTTPHEADER => [
                'Authorization: Bearer ' . RESEND_API_KEY,
                'Content-Type: application/json',
                'Accept: application/json'
            ],
            CURLOPT_CONNECTTIMEOUT => 5,
            CURLOPT_TIMEOUT => 15,
            CURLOPT_FOLLOWLOCATION => false,
            CURLOPT_SSL_VERIFYPEER => true,
            CURLOPT_SSL_VERIFYHOST => 2
        ])) {
            throw new RuntimeException('Unable to configure the Resend email request.');
        }

        if (curl_exec($curl) === false) {
            throw new RuntimeException('Resend email request failed: ' . curl_error($curl));
        }

        $status = (int)curl_getinfo($curl, CURLINFO_RESPONSE_CODE);
        if ($status < 200 || $status >= 300) {
            throw new RuntimeException('Resend email API returned HTTP ' . $status . '.');
        }
    } finally {
        curl_close($curl);
    }
}

function sendEmailMessage(string $recipient, string $subject, string $htmlBody, string $textBody): void {
    if (MAIL_TRANSPORT === 'resend'
        || (APP_ENV === 'production' && RESEND_API_KEY !== '')) {
        sendViaResend($recipient, $subject, $htmlBody, $textBody);
        return;
    }

    if (MAIL_TRANSPORT !== 'smtp') {
        throw new RuntimeException('Unsupported email transport configured.');
    }
    if (!MAIL_HOST || !MAIL_USERNAME || !MAIL_PASSWORD || !MAIL_FROM_ADDRESS) {
        throw new RuntimeException('SMTP email settings are incomplete.');
    }

    $mail = new PHPMailer(true);
    $mail->isSMTP();
    $mail->Timeout = 15;
    $mail->Host = MAIL_HOST;
    $mail->Port = MAIL_PORT;
    $mail->SMTPAuth = true;
    $mail->Username = MAIL_USERNAME;
    $mail->Password = MAIL_PASSWORD;
    $mail->SMTPSecure = MAIL_ENCRYPTION === 'ssl'
        ? PHPMailer::ENCRYPTION_SMTPS
        : PHPMailer::ENCRYPTION_STARTTLS;
    $mail->CharSet = 'UTF-8';
    $mail->setFrom(MAIL_FROM_ADDRESS, MAIL_FROM_NAME);
    $mail->addAddress($recipient);
    $mail->isHTML(true);
    $mail->Subject = $subject;
    $mail->Body = $htmlBody;
    $mail->AltBody = $textBody;
    try {
        $mail->send();
    } catch (Throwable $error) {
        if (RESEND_API_KEY !== ''
            && strpos(strtolower($error->getMessage()), 'could not authenticate') !== false) {
            error_log('HRMS SMTP authentication failed; retrying email through Resend.');
            sendViaResend($recipient, $subject, $htmlBody, $textBody);
            return;
        }
        throw $error;
    }
}

function sendAdminLoginVerificationEmail(string $recipient, string $otp): void {
    $htmlBody = '<p>A sign-in attempt for your HRMS Admin/HR account requires email verification.</p>'
        . '<p>Your six-digit verification code is:</p>'
        . '<p style="font-size:24px;font-weight:bold;letter-spacing:6px;">' . htmlspecialchars($otp, ENT_QUOTES, 'UTF-8') . '</p>'
        . '<p>This code expires in 5 minutes. If you did not attempt to sign in, you can ignore this email.</p>';
    $textBody = "Your HRMS login verification code is {$otp}. It expires in 5 minutes.";
    sendEmailMessage($recipient, 'HRMS Admin Login Verification Code', $htmlBody, $textBody);
}

function sendPasswordResetEmail(string $recipient, string $otp): void {
    $htmlBody = '<p>We received a request to reset your HRMS password.</p>'
        . '<p>Your verification code is:</p>'
        . '<p style="font-size:24px;font-weight:bold;letter-spacing:6px;">' . htmlspecialchars($otp, ENT_QUOTES, 'UTF-8') . '</p>'
        . '<p>This code will expire in 5 minutes.</p>'
        . '<p>If you did not request a password reset, you can ignore this email.</p>';
    $textBody = "Your HRMS password reset code is {$otp}. It expires in 5 minutes.";
    sendEmailMessage($recipient, 'Password Reset Verification', $htmlBody, $textBody);
}

function sendInterviewScheduledEmail(string $recipient, array $interview): void {
    $escape = static function ($value): string {
        return htmlspecialchars((string)$value, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
    };
    $details = [
        'Applicant' => $interview['applicant_name'],
        'Position' => $interview['position'] ?: 'Not specified',
        'Interview Stage' => $interview['stage'] ?: 'First Interview',
        'Interview Date' => $interview['interview_date'],
        'Interview Time' => $interview['interview_time'],
        'Interviewer' => $interview['interviewer'],
        'Location' => $interview['location'] ?: 'To be confirmed',
        'Notes' => $interview['notes'] ?: 'None'
    ];
    $rows = '';
    $plainDetails = [];
    foreach ($details as $label => $value) {
        $rows .= '<tr><th style="padding:8px 12px;text-align:left;vertical-align:top;border-bottom:1px solid #e5e7eb;">'
            . $escape($label) . '</th><td style="padding:8px 12px;border-bottom:1px solid #e5e7eb;">'
            . nl2br($escape($value)) . '</td></tr>';
        $plainDetails[] = $label . ': ' . $value;
    }

    $subject = '';
    $htmlBody = '';
    $textBody = '';
    if (($interview['stage'] ?? '') === 'First Interview') {
        $confirmationUrl = $escape($interview['confirmation_url'] ?? '');
        $subject = 'Please confirm your First Interview availability';
        $htmlBody = '<p>Hello ' . $escape($interview['applicant_name']) . ',</p>'
            . '<p>Are you available for your First Interview on the scheduled date and time? Please use one of the options below to confirm your availability.</p>'
            . '<table style="width:100%;max-width:640px;border-collapse:collapse;">' . $rows . '</table>'
            . '<p><a href="' . $confirmationUrl . '&amp;response=available" style="display:inline-block;margin:8px 8px 8px 0;padding:11px 18px;background:#15803d;color:#fff;text-decoration:none;border-radius:6px;">Yes, I can attend</a>'
            . '<a href="' . $confirmationUrl . '&amp;response=unavailable" style="display:inline-block;margin:8px 0;padding:11px 18px;background:#b91c1c;color:#fff;text-decoration:none;border-radius:6px;">No, I cannot attend</a></p>'
            . '<p>Please contact the Recruitment Team if you have questions.</p>';
        $textBody = "Hello {$interview['applicant_name']},\n\nAre you available for your First Interview on the scheduled date and time? Confirm here:\n"
            . ($interview['confirmation_url'] ?? '') . "&response=available\n"
            . "If you cannot attend, use this link:\n" . ($interview['confirmation_url'] ?? '') . "&response=unavailable\n\n"
            . implode("\n", $plainDetails)
            . "\n\nPlease contact the Recruitment Team if you have questions.";
    } else {
        $subject = 'Your Final Interview schedule';
        $htmlBody = '<p>Hello ' . $escape($interview['applicant_name']) . ',</p>'
            . '<p>Your <strong>Final Interview</strong> is scheduled for <strong>'
            . $escape($interview['interview_date']) . ' at ' . $escape($interview['interview_time'])
            . '</strong>. Please see the details below:</p>'
            . '<table style="width:100%;max-width:640px;border-collapse:collapse;">' . $rows . '</table>'
            . '<p>Please contact the Recruitment Team if you have any questions.</p>';
        $textBody = "Hello {$interview['applicant_name']},\n\nYour Final Interview is scheduled for {$interview['interview_date']} at {$interview['interview_time']}.\n\n"
            . implode("\n", $plainDetails)
            . "\n\nPlease contact the Recruitment Team if you have any questions.";
    }
    sendEmailMessage($recipient, $subject, $htmlBody, $textBody);
}
