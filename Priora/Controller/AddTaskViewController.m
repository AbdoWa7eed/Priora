//
//  AddTaskViewController.m
//  Priora
//
//  Created by Abdelrahman on 07/04/2026.
//
#import "AddTaskViewController.h"
#import "TaskStore.h"
#import "TaskListConsumerDelegate.h"
#import "NotificationManager.h"

@interface AddTaskViewController () <UITextViewDelegate>

@property (weak, nonatomic) IBOutlet UITextField *nameField;
@property (weak, nonatomic) IBOutlet UITextView *descriptionField;
@property (weak, nonatomic) IBOutlet UISegmentedControl *statusSegmentControl;
@property (weak, nonatomic) IBOutlet UISegmentedControl *prioritySegmentControl;
@property (weak, nonatomic) IBOutlet UIButton *saveButton;
@property (weak, nonatomic) IBOutlet UIButton *dateButton;
@property (weak, nonatomic) IBOutlet UILabel *screenTitleLabel;
@property (strong, nonatomic) TaskStore *store;
@property (strong, nonatomic) NSDate *tempDate;
@property (assign, nonatomic) BOOL wantsReminder;

@end

@implementation AddTaskViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.store = [TaskStore initStore];
    self.wantsReminder = NO;
    [self setupUI];
    [self checkEditMode];
}

- (void)setupUI {
    [self styleTextField:self.nameField];
    [self styleTextView:self.descriptionField];
    [self styleSegmentedControl:self.statusSegmentControl];
    [self styleSegmentedControl:self.prioritySegmentControl];
}

- (void)checkEditMode {
    if (self.currentTask) {
        self.screenTitleLabel.text = @"Edit Task";
        [self.saveButton setTitle:@"Update Task" forState:UIControlStateNormal];
        
        self.nameField.text = self.currentTask.title;
        self.descriptionField.text = self.currentTask.taskDescription;
        self.descriptionField.textColor = [UIColor labelColor];
        self.prioritySegmentControl.selectedSegmentIndex = self.currentTask.priority;
        
        [self configureStatusSegmentForEdit];
        
        if (self.currentTask.dueDate) {
            [self.dateButton setTitle:[self.currentTask dueDateString] forState:UIControlStateNormal];
        }

        if (self.currentTask.status == TaskStatusDone) {
            [self setUIEnabled:NO];
            self.screenTitleLabel.text = @"Task Details (Completed)";
        } else {
            [self setUIEnabled:YES];
        }
        
    } else {
        self.screenTitleLabel.text = @"New Task";
        [self.saveButton setTitle:@"Save Task" forState:UIControlStateNormal];
        [self configureStatusSegmentForNewTask];
        [self setUIEnabled:YES];
    }
}

- (void)setUIEnabled:(BOOL)enabled {
    self.nameField.enabled = enabled;
    self.descriptionField.editable = enabled;
    self.prioritySegmentControl.enabled = enabled;
    self.dateButton.enabled = enabled;
    self.saveButton.enabled = enabled;
    
    CGFloat alpha = enabled ? 1.0 : 0.6;
    self.nameField.alpha = alpha;
    self.descriptionField.alpha = alpha;
    self.prioritySegmentControl.alpha = alpha;
    self.dateButton.alpha = alpha;
}
- (void)configureStatusSegmentForNewTask {
    [self.statusSegmentControl removeAllSegments];
    [self.statusSegmentControl insertSegmentWithTitle:@"To Do" atIndex:0 animated:NO];
    [self.statusSegmentControl insertSegmentWithTitle:@"In Progress" atIndex:1 animated:NO];
    self.statusSegmentControl.selectedSegmentIndex = 0;
}

- (void)configureStatusSegmentForEdit {
    [self.statusSegmentControl removeAllSegments];
    [self.statusSegmentControl insertSegmentWithTitle:@"To Do" atIndex:0 animated:NO];
    [self.statusSegmentControl insertSegmentWithTitle:@"In Progress" atIndex:1 animated:NO];
    [self.statusSegmentControl insertSegmentWithTitle:@"Done" atIndex:2 animated:NO];
    self.statusSegmentControl.selectedSegmentIndex = self.currentTask.status;
    for (NSInteger i = 0; i < self.currentTask.status; i++) {
        [self.statusSegmentControl setEnabled:NO forSegmentAtIndex:i];
    }
}

- (void)styleTextField:(UITextField *)textField {
    textField.layer.cornerRadius = 10.0;
    textField.layer.borderWidth = 1.0;
    textField.layer.borderColor = [UIColor systemGray4Color].CGColor;
    textField.backgroundColor = [UIColor systemGray6Color];
    textField.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 12, 20)];
    textField.leftViewMode = UITextFieldViewModeAlways;
}

- (void)styleTextView:(UITextView *)textView {
    textView.layer.cornerRadius = 10.0;
    textView.layer.borderWidth = 1.0;
    textView.layer.borderColor = [UIColor systemGray4Color].CGColor;
    textView.backgroundColor = [UIColor systemGray6Color];
    textView.textContainerInset = UIEdgeInsetsMake(12, 8, 12, 8);
    textView.delegate = self;
    textView.text = @"Add task details here...";
    textView.textColor = [UIColor placeholderTextColor];
}

- (void)styleSegmentedControl:(UISegmentedControl *)segmentedControl {
    segmentedControl.selectedSegmentTintColor = [UIColor systemBlueColor];
    NSDictionary *selectedAttr = @{NSForegroundColorAttributeName: [UIColor whiteColor], NSFontAttributeName: [UIFont systemFontOfSize:13 weight:UIFontWeightBold]};
    NSDictionary *normalAttr = @{NSForegroundColorAttributeName: [UIColor secondaryLabelColor], NSFontAttributeName: [UIFont systemFontOfSize:13 weight:UIFontWeightMedium]};
    [segmentedControl setTitleTextAttributes:normalAttr forState:UIControlStateNormal];
    [segmentedControl setTitleTextAttributes:selectedAttr forState:UIControlStateSelected];
}

- (void)textViewDidBeginEditing:(UITextView *)textView {
    if ([textView.text isEqualToString:@"Add task details here..."]) {
        textView.text = @"";
        textView.textColor = [UIColor labelColor];
    }
}

- (void)textViewDidEndEditing:(UITextView *)textView {
    if (textView.text.length == 0) {
        textView.text = @"Add task details here...";
        textView.textColor = [UIColor placeholderTextColor];
    }
}

- (IBAction)selectDateAction:(id)sender {
    UIDatePicker *datePicker = [[UIDatePicker alloc] initWithFrame:CGRectMake(0, 0, 270, 200)];
    datePicker.datePickerMode = UIDatePickerModeDateAndTime;
    datePicker.minimumDate = [NSDate date];
    if (@available(iOS 14.0, *)) { datePicker.preferredDatePickerStyle = UIDatePickerStyleWheels; }
    
    NSDate *initialDate = self.currentTask ? self.currentTask.dueDate : self.tempDate;
    if (initialDate) { datePicker.date = initialDate; }

    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Select Date" message:@"\n\n\n\n\n\n\n\n\n" preferredStyle:UIAlertControllerStyleActionSheet];
    [alert.view addSubview:datePicker];
    
    [alert addAction:[UIAlertAction actionWithTitle:@"Select" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        NSDate *selectedDate = datePicker.date;
        if (self.currentTask) {
            self.currentTask.dueDate = selectedDate;
            [self.dateButton setTitle:[self.currentTask dueDateString] forState:UIControlStateNormal];
        } else {
            self.tempDate = selectedDate;
            [self.dateButton setTitle:[self dueDateStringFromDate:selectedDate] forState:UIControlStateNormal];
        }
        [self askForReminderPermission:selectedDate];
    }]];
    
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)askForReminderPermission:(NSDate *)date {
    UIAlertController *reminderAlert = [UIAlertController alertControllerWithTitle:@"Set Reminder"
                                                                           message:@"Would you like to be notified when this task is due?"
                                                                    preferredStyle:UIAlertControllerStyleAlert];
    
    [reminderAlert addAction:[UIAlertAction actionWithTitle:@"No" style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
        self.wantsReminder = NO;
    }]];
    
    [reminderAlert addAction:[UIAlertAction actionWithTitle:@"Yes" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        self.wantsReminder = YES;
    }]];
    
    [self presentViewController:reminderAlert animated:YES completion:nil];
}

- (NSString *)dueDateStringFromDate:(NSDate *)date {
    static NSDateFormatter *formatter = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        formatter = [[NSDateFormatter alloc] init];
        formatter.dateStyle = NSDateFormatterMediumStyle;
        formatter.timeStyle = NSDateFormatterShortStyle;
    });
    return [formatter stringFromDate:date];
}

- (IBAction)saveTaskAction:(id)sender {
    NSString *title = self.nameField.text;
    NSString *desc = self.descriptionField.text;
    BOOL isDescEmpty = [desc isEqualToString:@"Add task details here..."] || desc.length == 0;
    if (title.length == 0 || isDescEmpty) return;

    if (self.currentTask) {
        UIAlertController *confirmAlert = [UIAlertController alertControllerWithTitle:@"Update Task" message:@"Are you sure you want to save changes?" preferredStyle:UIAlertControllerStyleAlert];
        [confirmAlert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
        [confirmAlert addAction:[UIAlertAction actionWithTitle:@"Update" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [self performSave];
        }]];
        [self presentViewController:confirmAlert animated:YES completion:nil];
    } else {
        [self performSave];
    }
}

- (void)performSave {
    NSString *title = self.nameField.text;
    NSString *desc = self.descriptionField.text;
    TaskPriority priority = (TaskPriority)self.prioritySegmentControl.selectedSegmentIndex;
    TaskStatus status = (TaskStatus)self.statusSegmentControl.selectedSegmentIndex;

    Task *taskToNotify = nil;

    if (self.currentTask) {
        self.currentTask.title = title;
        self.currentTask.taskDescription = desc;
        self.currentTask.priority = priority;
        self.currentTask.status = status;
        [[TaskStore initStore] updateTask:self.currentTask];
        taskToNotify = self.currentTask;
    } else {
        Task* newTask = [[Task alloc] initWithTitle:title description:desc priority:priority dueDate:self.tempDate];
        newTask.status = status;
        [[TaskStore initStore] addTask:newTask];
        taskToNotify = newTask;
    }

    if (self.wantsReminder && taskToNotify) {
        [NotificationManager scheduleReminderForTask:taskToNotify];
    }

    if ([self.delegate respondsToSelector:@selector(notifyChange)]) {
        [self.delegate notifyChange];
    }
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end
