//
//  AddTaskViewController.m
//  Priora
//
//  Created by Abdelrahman on 07/04/2026.
//

#import "AddTaskViewController.h"

@interface AddTaskViewController () <UITextViewDelegate>

@property (weak, nonatomic) IBOutlet UITextField *nameField;
@property (weak, nonatomic) IBOutlet UITextView *descriptionField;
@property (weak, nonatomic) IBOutlet UISegmentedControl *statusSegmentControl;
@property (weak, nonatomic) IBOutlet UISegmentedControl *prioritySegmentControl;

@end

@implementation AddTaskViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupUI];
}

- (void)setupUI {
    [self styleTextField:self.nameField];
    [self styleTextView:self.descriptionField];
    [self styleSegmentedControl:self.statusSegmentControl];
    [self styleSegmentedControl:self.prioritySegmentControl];
}

- (void)styleTextField:(UITextField *)textField {
    textField.layer.cornerRadius = 10.0;
    textField.layer.borderWidth = 1.0;
    textField.layer.borderColor = [UIColor systemGray4Color].CGColor;
    textField.backgroundColor = [UIColor systemGray6Color];
    
    UIView *paddingView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 12, 20)];
    textField.leftView = paddingView;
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
    
    NSDictionary *selectedAttr = @{
        NSForegroundColorAttributeName: [UIColor whiteColor],
        NSFontAttributeName: [UIFont systemFontOfSize:13 weight:UIFontWeightBold]
    };
    
    NSDictionary *normalAttr = @{
        NSForegroundColorAttributeName: [UIColor secondaryLabelColor],
        NSFontAttributeName: [UIFont systemFontOfSize:13 weight:UIFontWeightMedium]
    };
    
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
}

- (IBAction)saveTaskAction:(id)sender {
    NSString *title = self.nameField.text;
    NSString *desc = self.descriptionField.text;
    
    BOOL isDescEmpty = [desc isEqualToString:@"Add task details here..."] || desc.length == 0;
    
    if (title.length == 0 || isDescEmpty) {
        return;
    }
    
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end
